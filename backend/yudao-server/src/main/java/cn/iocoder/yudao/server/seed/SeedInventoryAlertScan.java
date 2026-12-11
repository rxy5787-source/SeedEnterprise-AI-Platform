package cn.iocoder.yudao.server.seed;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.slf4j.LoggerFactory;
import java.math.BigDecimal;

@Component
public class SeedInventoryAlertScan {
    private final JdbcTemplate jdbc;
    private final TransactionTemplate tx;
    private long cursor;
    public SeedInventoryAlertScan(JdbcTemplate jdbc,PlatformTransactionManager manager){
        this.jdbc=jdbc;this.tx=new TransactionTemplate(manager);
    }
    @Scheduled(fixedDelay=30000,initialDelay=30000)
    public synchronized void scan(){
        var ids=jdbc.queryForList("SELECT id,tenant_id FROM seed_inventory_lot WHERE id>? ORDER BY id LIMIT 200",cursor);
        if(ids.isEmpty()){cursor=0;return;}
        for(var id:ids){
            long lot=((Number)id.get("id")).longValue(),tenant=((Number)id.get("tenant_id")).longValue();
            try{tx.executeWithoutResult(s->evaluate(tenant,lot));}
            catch(RuntimeException ex){LoggerFactory.getLogger(getClass()).warn("Inventory alert scan failed for lot {}",lot,ex);}
            cursor=lot;
        }
    }
    private void evaluate(long tenant,long lot){
        var rows=jdbc.queryForList("SELECT l.dept_id,l.warehouse_id,l.on_hand,l.reserved,l.unit,r.enabled,r.min_available,r.max_on_hand FROM seed_inventory_lot l LEFT JOIN seed_inventory_alert_rule r ON r.tenant_id=l.tenant_id AND r.dept_id=l.dept_id AND r.warehouse_id=l.warehouse_id WHERE l.tenant_id=? AND l.id=? FOR UPDATE",tenant,lot);
        if(rows.isEmpty())return;
        var r=rows.get(0);
        long dept=((Number)r.get("dept_id")).longValue(),warehouse=((Number)r.get("warehouse_id")).longValue();
        BigDecimal hand=(BigDecimal)r.get("on_hand"),reserved=(BigDecimal)r.get("reserved"),available=hand.subtract(reserved);
        boolean enabled=(Boolean.TRUE.equals(r.get("enabled"))||(r.get("enabled") instanceof Number n&&n.intValue()==1))&&"kg".equals(r.get("unit"));
        BigDecimal min=(BigDecimal)r.get("min_available"),max=(BigDecimal)r.get("max_on_hand");
        state(tenant,lot,dept,warehouse,"LOW_AVAILABLE",enabled&&min!=null&&available.compareTo(min)<0,available,min);
        state(tenant,lot,dept,warehouse,"HIGH_ON_HAND",enabled&&max!=null&&hand.compareTo(max)>0,hand,max);
        state(tenant,lot,dept,warehouse,"NEGATIVE_ON_HAND",hand.signum()<0,hand,BigDecimal.ZERO);
        state(tenant,lot,dept,warehouse,"INVALID_RESERVED",reserved.signum()<0||reserved.compareTo(hand)>0,reserved,hand);
    }
    private void state(long tenant,long lot,long dept,long warehouse,String type,boolean active,BigDecimal observed,BigDecimal threshold){
        if(active){
            jdbc.update("INSERT INTO seed_inventory_alert_state(tenant_id,lot_id,alert_type,dept_id,warehouse_id,active,episode,observed_qty,threshold_qty,opened_at) VALUES(?,?,?,?,?,1,1,?,?,CURRENT_TIMESTAMP(3)) ON DUPLICATE KEY UPDATE episode=episode+IF(active=0,1,0),opened_at=IF(active=0,CURRENT_TIMESTAMP(3),opened_at),resolved_at=NULL,observed_qty=VALUES(observed_qty),threshold_qty=VALUES(threshold_qty),dept_id=VALUES(dept_id),warehouse_id=VALUES(warehouse_id),active=1",tenant,lot,type,dept,warehouse,observed,threshold);
        }else{
            jdbc.update("UPDATE seed_inventory_alert_state SET active=0,resolved_at=CURRENT_TIMESTAMP(3) WHERE tenant_id=? AND lot_id=? AND alert_type=? AND active=1",tenant,lot,type);
        }
    }
}
