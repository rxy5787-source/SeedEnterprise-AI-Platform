package cn.iocoder.yudao.server.seed;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import java.sql.Statement;
import java.util.Objects;

@Component
public class SeedWorkflow {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    private final SeedTaskNotice notices;
    public SeedWorkflow(JdbcTemplate jdbc, SeedAccess access, SeedTaskNotice notices) {
        this.jdbc = jdbc;
        this.access = access;
        this.notices = notices;
    }
    private void requireTransaction() {
        if (!TransactionSynchronizationManager.isActualTransactionActive())
            throw new IllegalStateException("Workflow requires active transaction");
    }
    // Internal service only: caller must authorize and lock the business object first.
    public long history(String permission, long dept, String type, long id,
                        String action, String from, String to, String reason) {
        requireTransaction();
        var actor = access.require(permission);
        var key = new GeneratedKeyHolder();
        jdbc.update(c -> {
            var p = c.prepareStatement("""
                INSERT INTO seed_state_history
                (tenant_id,dept_id,creator,biz_type,biz_id,action,from_status,to_status,actor_id,reason,occurred_at)
                VALUES (?,?,?,?,?,?,?,?,?,?,CURRENT_TIMESTAMP)
                """, Statement.RETURN_GENERATED_KEYS);
            Object[] values = {actor.tenantId(),dept,Long.toString(actor.userId()),type,id,
                               action,from,to,actor.userId(),reason};
            for (int i=0;i<values.length;i++) p.setObject(i+1,values[i]);
            return p;
        },key);
        return Objects.requireNonNull(key.getKey()).longValue();
    }
    public void enqueue(String permission,long event,String type,long id,String action,
                        String role,Long candidateDept) {
        requireTransaction();
        var actor=access.require(permission);
        int n=jdbc.update("""
            INSERT INTO seed_task
            (tenant_id,dept_id,creator,biz_type,biz_id,action,candidate_role,candidate_dept_id,status,source_event_id)
            SELECT tenant_id,dept_id,?,?,?,?,?,?,'OPEN',id
            FROM seed_state_history WHERE tenant_id=? AND id=?
            """,Long.toString(actor.userId()),type,id,action,role,candidateDept,actor.tenantId(),event);
        if(n!=1) throw new IllegalStateException("Missing workflow event");
        Long taskId = jdbc.queryForObject("SELECT id FROM seed_task WHERE tenant_id=? AND source_event_id=? AND action=? AND biz_type=? AND biz_id=?", Long.class, actor.tenantId(),event,action,type,id);
        if(taskId != null) notices.afterCommit(actor.tenantId(),taskId);
    }
    public void claim(long taskId,int version) {
        requireTransaction();
        var actor=access.current();
        var row=jdbc.queryForMap("""
            SELECT action,candidate_role,candidate_dept_id FROM seed_task
            WHERE tenant_id=? AND id=? FOR UPDATE
            """,actor.tenantId(),taskId);
        access.require((String)row.get("action"));
        if(!actor.roles().contains(row.get("candidate_role"))
            || !(row.get("candidate_dept_id") instanceof Number dept)
            || dept.longValue()!=actor.deptId())
            throw new org.springframework.security.access.AccessDeniedException("Task unavailable");
        int n=jdbc.update("""
            UPDATE seed_task SET status='CLAIMED',assignee_id=?,claimed_at=CURRENT_TIMESTAMP,
            updater=?,version=version+1 WHERE tenant_id=? AND id=? AND version=?
            AND status='OPEN' AND assignee_id IS NULL
            """,actor.userId(),Long.toString(actor.userId()),actor.tenantId(),taskId,version);
        if(n!=1) throw new IllegalArgumentException("TASK_CONFLICT");
        history((String)row.get("action"),actor.deptId(),"task",taskId,"claim","OPEN","CLAIMED",null);
    }
    public void finish(String action,long taskId,int version,String type,long bizId) {
        requireTransaction();
        var actor=access.require(action);
        var row=jdbc.queryForMap("""
            SELECT candidate_dept_id,candidate_role,assignee_id,status FROM seed_task
            WHERE tenant_id=? AND id=? AND biz_type=? AND biz_id=? AND action=? FOR UPDATE
            """,actor.tenantId(),taskId,type,bizId,action);
        access.requireClaimedTask(actor,actor.tenantId(),number(row.get("candidate_dept_id")),
            (String)row.get("candidate_role"),number(row.get("assignee_id")),(String)row.get("status"));
        int n=jdbc.update("""
            UPDATE seed_task SET status='DONE',completed_at=CURRENT_TIMESTAMP,updater=?,version=version+1
            WHERE tenant_id=? AND id=? AND version=? AND status='CLAIMED'
            """,Long.toString(actor.userId()),actor.tenantId(),taskId,version);
        if(n!=1) throw new IllegalArgumentException("TASK_CONFLICT");
        history(action,actor.deptId(),"task",taskId,"finish","CLAIMED","DONE",null);
    }
    private static Long number(Object value) {
        return value==null?null:((Number)value).longValue();
    }
}
