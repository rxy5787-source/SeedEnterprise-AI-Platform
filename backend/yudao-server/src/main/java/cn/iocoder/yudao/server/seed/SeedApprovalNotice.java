package cn.iocoder.yudao.server.seed;

import cn.iocoder.yudao.framework.common.enums.UserTypeEnum;
import cn.iocoder.yudao.framework.tenant.core.util.TenantUtils;
import cn.iocoder.yudao.module.system.dal.dataobject.notify.NotifyTemplateDO;
import cn.iocoder.yudao.module.system.service.notify.NotifyMessageService;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import java.util.Map;
import org.slf4j.LoggerFactory;

@Component
public class SeedApprovalNotice {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    private final NotifyMessageService messages;
    private final TransactionTemplate tx;
    public SeedApprovalNotice(JdbcTemplate jdbc, SeedAccess access, NotifyMessageService messages, PlatformTransactionManager manager) {
        this.jdbc=jdbc; this.access=access; this.messages=messages; this.tx=new TransactionTemplate(manager);
    }
    public void enqueue(long tenant,long event,long dept,long recipient,long plan,int revision,String decision) {
        if(!TransactionSynchronizationManager.isActualTransactionActive()) throw new IllegalStateException("Approval notice requires transaction");
        jdbc.update("INSERT INTO seed_approval_notice_outbox(tenant_id,event_id,dept_id,recipient_id,plan_id,revision,decision) VALUES(?,?,?,?,?,?,?)",tenant,event,dept,recipient,plan,revision,decision);
    }
    public void enqueueReport(long tenant,long event,long dept,long recipient,long report,int revision,String decision) {
        if(!TransactionSynchronizationManager.isActualTransactionActive()) throw new IllegalStateException("Approval notice requires transaction");
        jdbc.update("INSERT INTO seed_approval_notice_outbox(tenant_id,event_id,dept_id,recipient_id,plan_id,revision,decision,biz_type) VALUES(?,?,?,?,?,?,?,'report')",tenant,event,dept,recipient,report,revision,decision);
    }
    public void enqueueException(long tenant,long event,long dept,long recipient,long id,String decision) {
        if(!TransactionSynchronizationManager.isActualTransactionActive()) throw new IllegalStateException("Approval notice requires transaction");
        jdbc.update("INSERT INTO seed_approval_notice_outbox(tenant_id,event_id,dept_id,recipient_id,plan_id,revision,decision,biz_type) VALUES(?,?,?,?,?,1,?,'exception')",tenant,event,dept,recipient,id,decision);
    }
    @Scheduled(fixedDelay=30000,initialDelay=30000)
    public void retryPending() {
        var rows=jdbc.queryForList("SELECT tenant_id,event_id FROM seed_approval_notice_outbox WHERE status='PENDING' AND next_attempt_at<=CURRENT_TIMESTAMP(3) ORDER BY next_attempt_at LIMIT 50");
        for(var row:rows) {
            long tenant=((Number)row.get("tenant_id")).longValue(), event=((Number)row.get("event_id")).longValue();
            TenantUtils.execute(tenant,()->{
                try { tx.executeWithoutResult(s->send(tenant,event)); }
                catch(RuntimeException ex) {
                    LoggerFactory.getLogger(SeedApprovalNotice.class).warn("Approval notice failed for event {}",event,ex);
                    jdbc.update("UPDATE seed_approval_notice_outbox SET status=CASE WHEN attempts>=4 THEN 'FAILED' ELSE 'PENDING' END,next_attempt_at=TIMESTAMPADD(SECOND,30*(attempts+1),CURRENT_TIMESTAMP(3)),attempts=attempts+1 WHERE tenant_id=? AND event_id=? AND status='PENDING'",tenant,event);
                }
            });
        }
    }
    private void send(long tenant,long event) {
        var rows=jdbc.queryForList("SELECT * FROM seed_approval_notice_outbox WHERE tenant_id=? AND event_id=? AND status='PENDING' AND next_attempt_at<=CURRENT_TIMESTAMP(3) FOR UPDATE",tenant,event);
        if(rows.isEmpty()) return;
        var row=rows.get(0);
        long recipient=((Number)row.get("recipient_id")).longValue(),dept=((Number)row.get("dept_id")).longValue();
        boolean report="report".equals(row.get("biz_type")), exception="exception".equals(row.get("biz_type"));
        boolean eligible=access.eligible(recipient,tenant,dept,(report||exception)?"seed_quality_operator":"seed_production_operator",exception?"exception:handle":report?"report:submit":"plan:submit");
        if(eligible) {
            Long templateId=jdbc.queryForObject("SELECT id FROM system_notify_template WHERE code='seed_approval_notice' AND status=0 AND deleted=0",Long.class);
            var template=new NotifyTemplateDO().setId(templateId).setCode("seed_approval_notice").setType(1).setNickname("审批结果");
            String result=switch(String.valueOf(row.get("decision"))) {case "approve" -> report?"审核通过，批次放行":"审批通过";case "reject" -> report?"审核拒绝，批次隔离":"审批拒绝";case "retest" -> "审核决定：重新检验";case "terminate" -> "审核决定：终止批次";default -> report?"审核退回，需重新检验":"审批退回";};
            messages.createNotifyMessage(recipient,UserTypeEnum.ADMIN.getValue(),template,"【"+(exception?"质量异常":report?"质量报告":"生产计划")+result+"】"+(exception?"":"提交版本 "+row.get("revision")+"，")+"请在"+((report||exception)?"质量管理":"生产管理")+"中查看审批记录。",Map.of(exception?"exceptionId":report?"reportId":"planId",String.valueOf(row.get("plan_id")),"revision",String.valueOf(row.get("revision")),"eventKey",Long.toString(event)));
        }
        jdbc.update("UPDATE seed_approval_notice_outbox SET status=?,attempts=attempts+1 WHERE tenant_id=? AND event_id=?",eligible?"SENT":"EXPIRED",tenant,event);
    }
}
