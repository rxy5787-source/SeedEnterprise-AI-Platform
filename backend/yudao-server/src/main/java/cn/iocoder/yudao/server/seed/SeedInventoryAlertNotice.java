package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.enums.UserTypeEnum;
import cn.iocoder.yudao.framework.tenant.core.util.TenantUtils;
import cn.iocoder.yudao.module.system.dal.dataobject.notify.NotifyTemplateDO;
import cn.iocoder.yudao.module.system.service.notify.NotifyMessageService;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.slf4j.LoggerFactory;
import java.util.Map;

@Component
public class SeedInventoryAlertNotice {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    private final NotifyMessageService messages;
    private final TransactionTemplate tx;
    private long cursor;
    public SeedInventoryAlertNotice(JdbcTemplate jdbc,SeedAccess access,NotifyMessageService messages,PlatformTransactionManager manager){
        this.jdbc=jdbc;this.access=access;this.messages=messages;this.tx=new TransactionTemplate(manager);
    }
    @Scheduled(fixedDelay=30000,initialDelay=45000)
    public synchronized void sendActive(){
        var lots=jdbc.queryForList("SELECT DISTINCT lot_id,tenant_id FROM seed_inventory_alert_state WHERE active=1 AND lot_id>? ORDER BY lot_id LIMIT 100",cursor);
        if(lots.isEmpty()){cursor=0;return;}
        for(var row:lots){
            long lot=((Number)row.get("lot_id")).longValue(),tenant=((Number)row.get("tenant_id")).longValue();
            try{TenantUtils.execute(tenant,()->{tx.executeWithoutResult(s->deliver(tenant,lot));});}
            catch(RuntimeException ex){LoggerFactory.getLogger(getClass()).warn("Inventory alert delivery failed for lot {}",lot,ex);}
            cursor=lot;
        }
    }
    private void deliver(long tenant,long lot){
        var states=jdbc.queryForList("SELECT alert_type,episode,dept_id FROM seed_inventory_alert_state WHERE tenant_id=? AND lot_id=? AND active=1 FOR UPDATE",tenant,lot);
        for(var state:states){
            long dept=((Number)state.get("dept_id")).longValue(),episode=((Number)state.get("episode")).longValue();
            String type=(String)state.get("alert_type");
            String label=switch(type){case "LOW_AVAILABLE"->"可用库存低于下限";case "HIGH_ON_HAND"->"在库数量超过上限";case "NEGATIVE_ON_HAND"->"负库存";case "INVALID_RESERVED"->"预留库存异常";default->null;};
            if(label==null)continue;
            var recipients=jdbc.queryForList("SELECT id FROM system_users WHERE tenant_id=? AND dept_id=? AND status=0 AND deleted=0",Long.class,tenant,dept);
            for(Long recipient:recipients){
                if(!access.eligible(recipient,tenant,dept,"seed_warehouse_manager","warehouse:write")||!access.eligible(recipient,tenant,dept,"seed_warehouse_manager","inventory:read"))continue;
                Long existing=jdbc.queryForObject("SELECT COUNT(*) FROM seed_inventory_alert_delivery WHERE tenant_id=? AND lot_id=? AND alert_type=? AND episode=? AND recipient_id=?",Long.class,tenant,lot,type,episode,recipient);
                if(existing!=null&&existing>0)continue;
                Long templateId=jdbc.queryForObject("SELECT id FROM system_notify_template WHERE code='seed_inventory_alert' AND status=0 AND deleted=0",Long.class);
                var template=new NotifyTemplateDO().setId(templateId).setCode("seed_inventory_alert").setType(1).setNickname("库存预警");
                messages.createNotifyMessage(recipient,UserTypeEnum.ADMIN.getValue(),template,"【库存预警】"+label+"，请查看库存批次当前状态。",Map.of("lotId",Long.toString(lot),"alertType",type,"episode",Long.toString(episode)));
                jdbc.update("INSERT INTO seed_inventory_alert_delivery(tenant_id,lot_id,alert_type,episode,recipient_id) VALUES(?,?,?,?,?)",tenant,lot,type,episode,recipient);
            }
        }
    }
}
