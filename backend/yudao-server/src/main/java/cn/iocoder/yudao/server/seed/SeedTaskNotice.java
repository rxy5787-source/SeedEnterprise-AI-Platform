package cn.iocoder.yudao.server.seed;

import cn.iocoder.yudao.framework.common.enums.UserTypeEnum;
import cn.iocoder.yudao.module.system.dal.dataobject.notify.NotifyTemplateDO;
import cn.iocoder.yudao.module.system.service.notify.NotifyMessageService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import java.util.Map;
import org.springframework.scheduling.annotation.Scheduled;
import cn.iocoder.yudao.framework.tenant.core.util.TenantUtils;

@Component
public class SeedTaskNotice {
    private static final Logger log = LoggerFactory.getLogger(SeedTaskNotice.class);
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    private final NotifyMessageService messages;
    private final TransactionTemplate transaction;
    public SeedTaskNotice(JdbcTemplate jdbc, SeedAccess access, NotifyMessageService messages,
                          PlatformTransactionManager manager) {
        this.jdbc = jdbc; this.access = access; this.messages = messages;
        transaction = new TransactionTemplate(manager);
        transaction.setPropagationBehavior(TransactionDefinition.PROPAGATION_REQUIRES_NEW);
    }
    public void afterCommit(long tenant, long taskId) {
        if (!TransactionSynchronizationManager.isSynchronizationActive())
            throw new IllegalStateException("Task notification requires transaction");
        Integer version = jdbc.queryForObject("SELECT version FROM seed_task WHERE tenant_id=? AND id=?", Integer.class, tenant, taskId);
        jdbc.update("INSERT INTO seed_task_notice_outbox (tenant_id,task_id,task_version) VALUES (?,?,?) ON DUPLICATE KEY UPDATE task_version=task_version", tenant, taskId, version);
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override public void afterCommit() {
                attempt(tenant, taskId, version);
            }
        });
    }
    @Scheduled(fixedDelay = 30000, initialDelay = 30000)
    public void retryPending() {
        var due = jdbc.queryForList("SELECT tenant_id,task_id,task_version FROM seed_task_notice_outbox WHERE status='PENDING' AND next_attempt_at<=CURRENT_TIMESTAMP(3) ORDER BY next_attempt_at LIMIT 50");
        for (var row : due) {
            attempt(((Number) row.get("tenant_id")).longValue(), ((Number) row.get("task_id")).longValue(), ((Number) row.get("task_version")).intValue());
        }
    }
    private void attempt(long tenant, long taskId, int version) {
        TenantUtils.execute(tenant, () -> {
            try {
                transaction.executeWithoutResult(status -> sendPending(tenant, taskId, version));
            } catch (RuntimeException ex) {
                log.warn("Task notification failed for task {}", taskId, ex);
                try {
                    transaction.executeWithoutResult(status -> jdbc.update(
                        "UPDATE seed_task_notice_outbox SET status=CASE WHEN attempts>=4 THEN 'FAILED' ELSE 'PENDING' END,next_attempt_at=TIMESTAMPADD(SECOND,30*(attempts+1),CURRENT_TIMESTAMP(3)),attempts=attempts+1 WHERE tenant_id=? AND task_id=? AND task_version=? AND status='PENDING'",
                        tenant, taskId, version));
                } catch (RuntimeException updateError) {
                    log.warn("Could not record notification retry for task {}", taskId, updateError);
                }
            }
        });
    }
    private void sendPending(long tenant, long taskId, int version) {
        var rows = jdbc.queryForList("SELECT status FROM seed_task_notice_outbox WHERE tenant_id=? AND task_id=? AND task_version=? AND next_attempt_at<=CURRENT_TIMESTAMP(3) FOR UPDATE", tenant, taskId, version);
        if (rows.isEmpty() || !"PENDING".equals(rows.get(0).get("status"))) return;
        boolean delivered = deliver(tenant, taskId, version);
        jdbc.update("UPDATE seed_task_notice_outbox SET status=?,sent_at=CASE WHEN ? THEN CURRENT_TIMESTAMP(3) ELSE NULL END,attempts=attempts+1 WHERE tenant_id=? AND task_id=? AND task_version=?", delivered ? "SENT" : "EXPIRED", delivered, tenant, taskId, version);
    }
    private boolean deliver(long tenant, long taskId, int version) {
        var task = jdbc.queryForMap("SELECT candidate_dept_id,candidate_role,action,status,assignee_id,version FROM seed_task WHERE tenant_id=? AND id=? FOR UPDATE", tenant, taskId);
        if (((Number) task.get("version")).intValue() != version) return false;
        if (!(task.get("candidate_dept_id") instanceof Number dept)) return false;
        String state = (String) task.get("status");
        if (!"OPEN".equals(state) && !"CLAIMED".equals(state)) return false;
        String scope = "OPEN".equals(state) ? "available" : "mine";
        var templateIds = jdbc.queryForList("SELECT id FROM system_notify_template WHERE code=? AND status=0 AND deleted=0", Long.class, "seed_task_notice");
        if (templateIds.size() != 1) throw new IllegalStateException("Task notification template unavailable");
        var template = new NotifyTemplateDO().setId(templateIds.get(0)).setCode("seed_task_notice").setType(1).setNickname("业务待办");
        var recipients = jdbc.queryForList("SELECT id FROM system_users WHERE tenant_id=? AND dept_id=? AND status=0 AND deleted=0 AND (? IS NULL OR id=?)", Long.class,
            tenant, dept.longValue(), task.get("assignee_id"), task.get("assignee_id"));
        boolean delivered = false;
        for (Long recipient : recipients) {
            if (!access.eligible(recipient, tenant, dept.longValue(), (String) task.get("candidate_role"), (String) task.get("action"))) continue;
            String key = taskId + ":" + task.get("version");
            Long existing = jdbc.queryForObject("SELECT COUNT(*) FROM system_notify_message WHERE user_id=? AND user_type=? AND template_code=? AND deleted=0 AND JSON_UNQUOTE(JSON_EXTRACT(CASE WHEN JSON_VALID(template_params) THEN template_params ELSE NULL END,'$.eventKey'))=?", Long.class,
                recipient, UserTypeEnum.ADMIN.getValue(), "seed_task_notice", key);
            delivered = true;
            if (existing != null && existing > 0) continue;
            messages.createNotifyMessage(recipient, UserTypeEnum.ADMIN.getValue(), template,
                noticeContent((String) task.get("action"), scope),
                Map.of("taskId", Long.toString(taskId), "scope", scope, "eventKey", key));
        }
        return delivered;
    }
    private static String noticeContent(String action, String scope) {
        String label = switch (action == null ? "" : action) {
            case "plan:review" -> "生产计划审批";
            case "harvest:complete" -> "收获登记";
            case "processing:complete" -> "加工登记";
            case "report:submit" -> "质量检验报告提交";
            case "report:review" -> "质量检验报告审核";
            case "exception:handle" -> "质量异常处理";
            case "exception:decide" -> "质量异常审核";
            case "receipt:confirm" -> "仓储入库确认";
            case "variety:activate" -> "品种启用";
            case "standard:activate" -> "质量标准启用";
            default -> "业务待办";
        };
        return "available".equals(scope)
            ? "【" + label + "】有新任务可领取，请点击立即处理查看任务详情。"
            : "【" + label + "】有任务已分配给您，请点击立即处理进入办理界面。";
    }

}
