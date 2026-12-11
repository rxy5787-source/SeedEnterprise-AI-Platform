package cn.iocoder.yudao.server.seed;
import org.springframework.stereotype.Service;
import org.springframework.jdbc.core.JdbcTemplate;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.*;

@Service
public class SeedQualityExceptionService {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    private final SeedIdempotency idem;
    private final SeedWorkflow workflow;
    private final SeedTaskRouting routing;
    private final ObjectMapper json;
    private final SeedApprovalNotice approvalNotices;
    public SeedQualityExceptionService(JdbcTemplate jdbc,SeedAccess access,SeedIdempotency idem,SeedWorkflow workflow,SeedTaskRouting routing,ObjectMapper json,SeedApprovalNotice approvalNotices){
        this.jdbc=jdbc;this.access=access;this.idem=idem;this.workflow=workflow;this.routing=routing;this.json=json;this.approvalNotices=approvalNotices;
    }
    public record Handle(int expectedVersion,long taskId,int taskVersion,String disposition,long reviewerDeptId){}
    public record Decide(int expectedVersion,long taskId,int taskVersion,String decision,String reason,long qualityDeptId){}
    private void authorize(SeedAccess.Actor a,long id,long taskId,String action){
        var t=jdbc.queryForMap("SELECT assignee_id,candidate_dept_id,candidate_role FROM seed_task WHERE tenant_id=? AND id=? AND biz_type='exception' AND biz_id=? AND action=?",a.tenantId(),taskId,id,action);
        if(!Objects.equals(t.get("assignee_id"),a.userId())||!Objects.equals(t.get("candidate_dept_id"),a.deptId())||!a.roles().contains(t.get("candidate_role")))
            throw new org.springframework.security.access.AccessDeniedException("Task unavailable");
    }
    private Map<String,Object> lock(SeedAccess.Actor a,long id,int version){
        Long batch=jdbc.queryForObject("SELECT batch_id FROM seed_quality_exception WHERE tenant_id=? AND id=?",Long.class,a.tenantId(),id);
        String status=jdbc.queryForObject("SELECT status FROM seed_processing_batch WHERE tenant_id=? AND id=? FOR UPDATE",String.class,a.tenantId(),batch);
        if(!"QUARANTINED".equals(status)) throw new IllegalArgumentException("STATE_CONFLICT");
        var row=jdbc.queryForMap("SELECT * FROM seed_quality_exception WHERE tenant_id=? AND id=? FOR UPDATE",a.tenantId(),id);
        SeedRules.version(((Number)row.get("version")).intValue(),version);
        return row;
    }
    public String handle(String key,long id,Handle b){
        if(b==null||id<=0||b.taskId()<=0||b.disposition()==null||b.disposition().isBlank()||b.disposition().length()>4000) throw new IllegalArgumentException("INVALID_INPUT");
        var a=access.require("exception:handle");
        return idem.execute("exception:handle",key,encode(List.of(id,b)),()->authorize(a,id,b.taskId(),"exception:handle"),()->{
            var row=lock(a,id,b.expectedVersion());
            String next=SeedRules.transition("exception",(String)row.get("status"),"handle");
            long dept=routing.resolve("exception:handle",b.reviewerDeptId(),"seed_quality_reviewer","exception:decide");
            int n=jdbc.update("UPDATE seed_quality_exception SET disposition=?,handler_id=?,handled_at=CURRENT_TIMESTAMP,status=?,version=version+1,updater=? WHERE tenant_id=? AND id=? AND version=?",b.disposition(),a.userId(),next,Long.toString(a.userId()),a.tenantId(),id,b.expectedVersion());
            if(n!=1) throw new IllegalArgumentException("VERSION_CONFLICT");
            workflow.finish("exception:handle",b.taskId(),b.taskVersion(),"exception",id);
            long event=workflow.history("exception:handle",((Number)row.get("dept_id")).longValue(),"exception",id,"handle","OPEN",next,b.disposition());
            workflow.enqueue("exception:handle",event,"exception",id,"exception:decide","seed_quality_reviewer",dept);
            return Long.toString(id);
        });
    }
    public String decide(String key,long id,Decide b){
        if(b==null||id<=0||b.taskId()<=0||!("retest".equals(b.decision())||"terminate".equals(b.decision()))||b.reason()==null||b.reason().isBlank()||b.reason().length()>4000) throw new IllegalArgumentException("INVALID_INPUT");
        var a=access.require("exception:decide");
        return idem.execute("exception:decide",key,encode(List.of(id,b)),()->authorize(a,id,b.taskId(),"exception:decide"),()->{
            var row=lock(a,id,b.expectedVersion());
            String next=SeedRules.transition("exception",(String)row.get("status"),b.decision());
            long handler=((Number)row.get("handler_id")).longValue();
            SeedRules.independentReview(handler,a.userId());
            boolean retest="retest".equals(b.decision());
            long dept=retest?routing.resolve("exception:decide",b.qualityDeptId(),"seed_quality_operator","report:submit"):0;
            long batch=((Number)row.get("batch_id")).longValue();
            String batchNext=retest?"PENDING_TEST":"TERMINATED";
            int n=jdbc.update("UPDATE seed_quality_exception SET status=?,version=version+1,updater=? WHERE tenant_id=? AND id=? AND version=?",next,Long.toString(a.userId()),a.tenantId(),id,b.expectedVersion());
            if(n!=1) throw new IllegalArgumentException("VERSION_CONFLICT");
            jdbc.update("INSERT INTO seed_approval(tenant_id,dept_id,creator,biz_type,biz_id,submission_revision,submitter_id,reviewer_id,decision,reason,reviewed_at) VALUES(?,?,?,'exception',?,1,?,?,?,?,CURRENT_TIMESTAMP)",a.tenantId(),a.deptId(),Long.toString(a.userId()),id,handler,a.userId(),b.decision(),b.reason());
            jdbc.update("UPDATE seed_processing_batch SET status=?,termination_reason=?,version=version+1,updater=? WHERE tenant_id=? AND id=?",batchNext,retest?null:b.reason(),Long.toString(a.userId()),a.tenantId(),batch);
            workflow.finish("exception:decide",b.taskId(),b.taskVersion(),"exception",id);
            long approvalEvent=workflow.history("exception:decide",((Number)row.get("dept_id")).longValue(),"exception",id,b.decision(),"HANDLED",next,b.reason());
            var handlerDepts=jdbc.queryForList("SELECT candidate_dept_id FROM seed_task WHERE tenant_id=? AND biz_type='exception' AND biz_id=? AND action='exception:handle' AND status='DONE' AND assignee_id=? ORDER BY id DESC LIMIT 1",Long.class,a.tenantId(),id,handler);
            if(!handlerDepts.isEmpty() && handlerDepts.get(0)!=null) approvalNotices.enqueueException(a.tenantId(),approvalEvent,handlerDepts.get(0),handler,id,b.decision());
            Long batchDept=jdbc.queryForObject("SELECT dept_id FROM seed_processing_batch WHERE tenant_id=? AND id=?",Long.class,a.tenantId(),batch);
            long event=workflow.history("exception:decide",Objects.requireNonNull(batchDept),"processing_batch",batch,b.decision(),"QUARANTINED",batchNext,b.reason());
            if(retest) workflow.enqueue("exception:decide",event,"processing_batch",batch,"report:submit","seed_quality_operator",dept);
            return Long.toString(id);
        });
    }
    private String encode(Object value){
        try{return json.writeValueAsString(value);}catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new IllegalArgumentException("INVALID_INPUT",e);}
    }
}
