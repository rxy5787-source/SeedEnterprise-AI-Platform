package cn.iocoder.yudao.server.seed;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Service;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.math.BigDecimal;
import java.sql.Statement;
import java.util.Objects;

@Service
public class SeedProcessingService {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    private final SeedIdempotency idem;
    private final SeedWorkflow workflow;
    private final SeedTaskRouting routing;
    private final ObjectMapper json;
    public SeedProcessingService(JdbcTemplate jdbc,SeedAccess access,SeedIdempotency idem,SeedWorkflow workflow,SeedTaskRouting routing,ObjectMapper json){
        this.jdbc=jdbc;this.access=access;this.idem=idem;this.workflow=workflow;this.routing=routing;this.json=json;
    }
    public record Process(int expectedVersion,long taskId,int taskVersion,String batchNo,String input,String output,String loss,String lossReason,String packageSpec,long qualityDeptId,String draftExecutionId){}
    public String process(String key,long sourceId,Process b){
        if(b==null||sourceId<=0||b.taskId()<=0||b.batchNo()==null||b.batchNo().isBlank()||b.batchNo().length()>64||
            (b.packageSpec()!=null&&b.packageSpec().length()>128)) throw new IllegalArgumentException("INVALID_INPUT");
        SeedRules.processing(b.input(),b.output(),b.loss(),b.lossReason());
        BigDecimal input=SeedRules.quantity(b.input(),true),output=SeedRules.quantity(b.output(),false),loss=SeedRules.quantity(b.loss(),false);
        var actor=access.require("processing:complete");
        String payload;
        try{payload=json.writeValueAsString(java.util.List.of(sourceId,b));}catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new IllegalArgumentException("INVALID_INPUT",e);}
        return idem.execute("processing:complete",key,payload,()->{
            var task=jdbc.queryForMap("SELECT assignee_id,candidate_dept_id,candidate_role FROM seed_task WHERE tenant_id=? AND id=? AND biz_type='production_batch' AND biz_id=? AND action='processing:complete'",actor.tenantId(),b.taskId(),sourceId);
            if(!Objects.equals(task.get("assignee_id"),actor.userId())||!Objects.equals(task.get("candidate_dept_id"),actor.deptId())||!actor.roles().contains(task.get("candidate_role")))
                throw new org.springframework.security.access.AccessDeniedException("Task unavailable");
        },()->{
            var source=jdbc.queryForMap("SELECT plan_id,harvest_qty,status,version,dept_id FROM seed_production_batch WHERE tenant_id=? AND id=? FOR UPDATE",actor.tenantId(),sourceId);
            SeedRules.version(((Number)source.get("version")).intValue(),b.expectedVersion());
            if(!"AVAILABLE".equals(source.get("status"))) throw new IllegalArgumentException("STATE_CONFLICT");
            BigDecimal consumed=jdbc.queryForObject("SELECT COALESCE(SUM(input_qty),0) FROM seed_batch_relation WHERE tenant_id=? AND production_batch_id=?",BigDecimal.class,actor.tenantId(),sourceId);
            BigDecimal remaining=((BigDecimal)source.get("harvest_qty")).subtract(Objects.requireNonNull(consumed)).subtract(input);
            if(remaining.signum()<0) throw new IllegalArgumentException("QUANTITY_EXCEEDED");
            Long variety=jdbc.queryForObject("SELECT variety_id FROM seed_production_plan WHERE tenant_id=? AND id=?",Long.class,actor.tenantId(),source.get("plan_id"));
            boolean terminated=output.signum()==0;
            if(!terminated) routing.resolve("processing:complete",b.qualityDeptId(),"seed_quality_operator","report:submit");
            String status=terminated?"TERMINATED":"PENDING_TEST";
            var holder=new GeneratedKeyHolder();
            jdbc.update(c->{var ps=c.prepareStatement("INSERT INTO seed_processing_batch(tenant_id,dept_id,creator,batch_no,variety_id,input_qty,output_qty,loss_qty,loss_reason,unit,package_spec,processed_at,status,termination_reason) VALUES(?,?,?,?,?,?,?,?,?,'kg',?,CURRENT_TIMESTAMP,?,?)",Statement.RETURN_GENERATED_KEYS);
                Object[] args={actor.tenantId(),actor.deptId(),Long.toString(actor.userId()),b.batchNo(),variety,input,output,loss,b.lossReason(),b.packageSpec(),status,terminated?b.lossReason():null};
                for(int i=0;i<args.length;i++)ps.setObject(i+1,args[i]);return ps;},holder);
            long id=Objects.requireNonNull(holder.getKey()).longValue();
            jdbc.update("INSERT INTO seed_batch_relation(tenant_id,dept_id,creator,production_batch_id,processing_batch_id,input_qty,unit) VALUES(?,?,?,?,?,?,'kg')",actor.tenantId(),actor.deptId(),Long.toString(actor.userId()),sourceId,id,input);
            String next=remaining.signum()==0?"EXHAUSTED":"AVAILABLE";
            int n=jdbc.update("UPDATE seed_production_batch SET status=?,version=version+1,updater=? WHERE tenant_id=? AND id=? AND version=?",next,Long.toString(actor.userId()),actor.tenantId(),sourceId,b.expectedVersion());
            if(n!=1) throw new IllegalArgumentException("VERSION_CONFLICT");
            workflow.finish("processing:complete",b.taskId(),b.taskVersion(),"production_batch",sourceId);
            long event=workflow.history("processing:complete",((Number)source.get("dept_id")).longValue(),"production_batch",sourceId,"consume","AVAILABLE",next,null);
            if(remaining.signum()>0) workflow.enqueue("processing:complete",event,"production_batch",sourceId,"processing:complete","seed_processing_operator",actor.deptId());
            long created=workflow.history("processing:complete",actor.deptId(),"processing_batch",id,"create",null,status,b.lossReason());
            if(!terminated) workflow.enqueue("processing:complete",created,"processing_batch",id,"report:submit","seed_quality_operator",b.qualityDeptId());
            if(b.draftExecutionId()!=null&&!b.draftExecutionId().isBlank()){
                long executionId;
                try{executionId=Long.parseLong(b.draftExecutionId());}catch(NumberFormatException e){throw new IllegalArgumentException("INVALID_INPUT");}
                var snapshots=jdbc.queryForList("SELECT d.fields_json FROM seed_assistant_draft_snapshot d JOIN seed_assistant_execution e ON e.id=d.execution_id WHERE d.execution_id=? AND d.skill='processing' AND d.business_id=? AND d.task_id=? AND e.tenant_id=? AND e.actor_id=? AND e.dept_id=? AND e.status='SUCCEEDED' AND e.operation='draft' FOR UPDATE",executionId,sourceId,b.taskId(),actor.tenantId(),actor.userId(),actor.deptId());
                if(snapshots.size()!=1)throw new org.springframework.security.access.AccessDeniedException("Draft unavailable");
                try{
                    var original=json.readTree(String.valueOf(snapshots.get(0).get("fields_json")));
                    var comparison=json.createObjectNode();
                    String[] keys={"batchNo","input","output","loss","lossReason","packageSpec"};
                    String[] values={b.batchNo(),input.toPlainString(),output.toPlainString(),loss.toPlainString(),b.lossReason(),b.packageSpec()};
                    for(int i=0;i<keys.length;i++){
                        var node=original.get(keys[i]);
                        if(node==null||!node.isTextual()||node.asText().isBlank()){comparison.put(keys[i],"NOT_EXTRACTED");continue;}
                        boolean equal=Objects.equals(node.asText(),values[i]);
                        if(i>=1&&i<=3){try{equal=new BigDecimal(node.asText()).compareTo(new BigDecimal(values[i]))==0;}catch(NumberFormatException ignored){equal=false;}}
                        comparison.put(keys[i],equal?"UNCHANGED":"CHANGED");
                    }
                    jdbc.update("INSERT INTO seed_assistant_processing_outcome(execution_id,processing_batch_id,tenant_id,comparison_json) VALUES(?,?,?,?)",executionId,id,actor.tenantId(),json.writeValueAsString(comparison));
                }catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new IllegalArgumentException("INVALID_INPUT",e);}
            }
            return Long.toString(id);
        });
    }
}
