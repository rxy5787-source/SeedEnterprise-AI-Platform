package cn.iocoder.yudao.server.seed;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.security.access.AccessDeniedException;
import java.util.*;

@Service
public class SeedTaskService {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    private final SeedWorkflow workflow;
    public SeedTaskService(JdbcTemplate jdbc,SeedAccess access,SeedWorkflow workflow) {
        this.jdbc=jdbc;this.access=access;this.workflow=workflow;
    }
    // Bounded cursor scan; filter permissions before returning any task.
    public List<Map<String,Object>> page(String scope,long before,int limit) {
        var actor=access.current();
        if(limit<1||limit>100||before<=0) throw new IllegalArgumentException("INVALID_INPUT");
        String predicate=switch(scope) {
            case "mine" -> "status='CLAIMED' AND assignee_id=?";
            case "done" -> "status='DONE' AND assignee_id=?";
            case "available" -> "status='OPEN' AND assignee_id IS NULL AND candidate_dept_id=?";
            default -> throw new IllegalArgumentException("INVALID_INPUT");
        };
        long subject="available".equals(scope)?actor.deptId():actor.userId();
        return jdbc.queryForList("SELECT id,biz_type,biz_id,action,candidate_role,candidate_dept_id,status,version,create_time FROM seed_task WHERE tenant_id=? AND id<? AND "+predicate+" ORDER BY id DESC LIMIT ?",actor.tenantId(),before,subject,limit)
            .stream().filter(r->actor.roles().contains(r.get("candidate_role"))
                && r.get("candidate_dept_id") instanceof Number d && d.longValue()==actor.deptId()
                && access.allows(actor,(String)r.get("action"))).toList();
    }
    @Transactional(rollbackFor=Exception.class)
    public void assign(long taskId,int version,long userId,String reason) {
        dispatch(taskId,version,userId,reason);
    }
    @Transactional(rollbackFor=Exception.class)
    public void transfer(long taskId,int version,String reason) {
        dispatch(taskId,version,null,reason);
    }
    private void dispatch(long id,int version,Long target,String reason) {
        String permission=target==null?"task:transfer":"task:assign";
        var actor=access.require(permission);
        if(reason==null||reason.isBlank()||reason.length()>1000) throw new IllegalArgumentException("INVALID_INPUT");
        var row=jdbc.queryForMap("SELECT * FROM seed_task WHERE tenant_id=? AND id=? FOR UPDATE",actor.tenantId(),id);
        // Conservative P0: dispatcher may only manage own department's candidate queue.
        if(!(row.get("candidate_dept_id") instanceof Number dept)||dept.longValue()!=actor.deptId())
            throw new AccessDeniedException("Task unavailable");
        String old=(String)row.get("status");
        if(target==null ? !"CLAIMED".equals(old) : !"OPEN".equals(old))
            throw new IllegalArgumentException("TASK_CONFLICT");
        if(target!=null&&!access.eligible(target,actor.tenantId(),dept.longValue(),(String)row.get("candidate_role"),(String)row.get("action")))
            throw new AccessDeniedException("Candidate unavailable");
        String next=target==null?"OPEN":"CLAIMED";
        int changed=jdbc.update("UPDATE seed_task SET status=?,assignee_id=?,claimed_at=IF(? IS NULL,NULL,CURRENT_TIMESTAMP),updater=?,version=version+1 WHERE tenant_id=? AND id=? AND version=? AND status=?",next,target,target,Long.toString(actor.userId()),actor.tenantId(),id,version,old);
        if(changed!=1) throw new IllegalArgumentException("TASK_CONFLICT");
        workflow.history(permission,actor.deptId(),"task",id,permission,old,next,reason);
    }
}
