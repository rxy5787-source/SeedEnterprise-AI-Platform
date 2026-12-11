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
    private final SeedTaskNotice notices;
    public SeedTaskService(JdbcTemplate jdbc,SeedAccess access,SeedWorkflow workflow,SeedTaskNotice notices) {
        this.jdbc=jdbc;this.access=access;this.workflow=workflow;this.notices=notices;
    }
    @Transactional(rollbackFor=Exception.class)
    public void claim(long id,int version){
        if(id<=0||version<0) throw new IllegalArgumentException("INVALID_INPUT");
        workflow.claim(id,version);
    }
    public record TaskPage(List<Map<String,Object>> items, String nextCursor) {}
    public Map<String,String> noticeState(long id) {
        var actor=access.current();
        if(id<=0) throw new IllegalArgumentException("INVALID_INPUT");
        var rows=jdbc.queryForList("SELECT candidate_role,action,status,assignee_id FROM seed_task WHERE tenant_id=? AND candidate_dept_id=? AND id=?",actor.tenantId(),actor.deptId(),id);
        if(rows.isEmpty()) return Map.of("state","unavailable");
        var row=rows.get(0);
        if(!actor.roles().contains(row.get("candidate_role")) || !access.allows(actor,(String)row.get("action"))) return Map.of("state","unavailable");
        boolean own=row.get("assignee_id") instanceof Number n && n.longValue()==actor.userId();
        String state=(String)row.get("status");
        if("OPEN".equals(state)&&row.get("assignee_id")==null) return Map.of("state","available");
        if("CLAIMED".equals(state)&&own) return Map.of("state","mine");
        if("DONE".equals(state)&&own) return Map.of("state","done");
        return Map.of("state","unavailable");
    }
    public TaskPage page(String scope,long before,int limit) {
        var actor=access.current();
        if(limit<1||limit>100||before<=0) throw new IllegalArgumentException("INVALID_INPUT");
        String predicate=switch(scope) {
            case "mine" -> "status='CLAIMED' AND assignee_id=?";
            case "done" -> "status='DONE' AND assignee_id=?";
            case "available" -> "status='OPEN' AND assignee_id IS NULL AND candidate_dept_id=?";
            default -> throw new IllegalArgumentException("INVALID_INPUT");
        };
        long subject="available".equals(scope)?actor.deptId():actor.userId();
        var items=new ArrayList<Map<String,Object>>();
        long cursor=before;
        // Bound work even if many rows are no longer authorized. Cursor advances over scanned rows.
        for(int scanned=0;scanned<1000;) {
            var rows=jdbc.queryForList("SELECT id,biz_type,biz_id,action,candidate_role,candidate_dept_id,status,version,create_time, CASE WHEN status IN ('CLAIMED','DONE') THEN CASE biz_type WHEN 'plan' THEN (SELECT p.plan_no FROM seed_production_plan p WHERE p.tenant_id=seed_task.tenant_id AND p.id=seed_task.biz_id) WHEN 'production_batch' THEN (SELECT p.batch_no FROM seed_production_batch p WHERE p.tenant_id=seed_task.tenant_id AND p.id=seed_task.biz_id) WHEN 'processing_batch' THEN (SELECT p.batch_no FROM seed_processing_batch p WHERE p.tenant_id=seed_task.tenant_id AND p.id=seed_task.biz_id) WHEN 'report' THEN (SELECT p.report_no FROM seed_quality_report p WHERE p.tenant_id=seed_task.tenant_id AND p.id=seed_task.biz_id) WHEN 'exception' THEN (SELECT CONCAT('关联批次 ',p.batch_no) FROM seed_quality_exception e JOIN seed_processing_batch p ON p.tenant_id=e.tenant_id AND p.id=e.batch_id WHERE e.tenant_id=seed_task.tenant_id AND e.id=seed_task.biz_id) WHEN 'release' THEN (SELECT CONCAT('关联批次 ',p.batch_no) FROM seed_quality_release e JOIN seed_processing_batch p ON p.tenant_id=e.tenant_id AND p.id=e.batch_id WHERE e.tenant_id=seed_task.tenant_id AND e.id=seed_task.biz_id) END END AS business_no FROM seed_task WHERE tenant_id=? AND id<? AND candidate_dept_id=? AND "+predicate+" ORDER BY id DESC LIMIT 100",actor.tenantId(),cursor,actor.deptId(),subject);
            for(var row:rows) {
                cursor=((Number)row.get("id")).longValue();
                scanned++;
                if(actor.roles().contains(row.get("candidate_role")) && access.allows(actor,(String)row.get("action"))) {
                    var safe=new LinkedHashMap<>(row);
                    for(String field:List.of("id","biz_id","candidate_dept_id")) safe.put(field,String.valueOf(row.get(field)));
                    items.add(safe);
                    if(items.size()==limit) return new TaskPage(List.copyOf(items),Long.toString(cursor));
                }
            }
            if(rows.size()<100) return new TaskPage(List.copyOf(items),null);
        }
        return new TaskPage(List.copyOf(items),Long.toString(cursor));
    }
    public TaskPage dispatchPage(long before,int limit){
        var actor=access.require("task:assign");
        if(before<=0||limit<1||limit>100)throw new IllegalArgumentException("INVALID_INPUT");
        var rows=jdbc.queryForList("SELECT id,biz_type,biz_id,action,candidate_role,candidate_dept_id,assignee_id,status,version,create_time FROM seed_task WHERE tenant_id=? AND candidate_dept_id=? AND id<? AND status IN ('OPEN','CLAIMED') ORDER BY id DESC LIMIT ?",actor.tenantId(),actor.deptId(),before,limit);
        for(var row:rows)for(String field:List.of("id","biz_id","candidate_dept_id","assignee_id"))if(row.get(field)!=null)row.put(field,String.valueOf(row.get(field)));
        return new TaskPage(rows,rows.size()==limit?String.valueOf(rows.get(rows.size()-1).get("id")):null);
    }
    public List<Map<String,Object>> candidates(long taskId){
        var actor=access.require("task:assign");
        var task=jdbc.queryForMap("SELECT candidate_role,action FROM seed_task WHERE tenant_id=? AND candidate_dept_id=? AND id=? AND status='OPEN'",actor.tenantId(),actor.deptId(),taskId);
        var rows=jdbc.queryForList("SELECT id,nickname FROM system_users WHERE tenant_id=? AND dept_id=? AND status=0 AND deleted=0 ORDER BY id LIMIT 500",actor.tenantId(),actor.deptId());
        return rows.stream().filter(row->access.eligible(((Number)row.get("id")).longValue(),actor.tenantId(),actor.deptId(),(String)task.get("candidate_role"),(String)task.get("action"))).map(row->Map.<String,Object>of("id",String.valueOf(row.get("id")),"name",String.valueOf(row.get("nickname")))).toList();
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
        notices.afterCommit(actor.tenantId(),id);
    }
}
