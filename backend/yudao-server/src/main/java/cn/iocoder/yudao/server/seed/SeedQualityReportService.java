package cn.iocoder.yudao.server.seed;
import org.springframework.stereotype.Service;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.sql.Statement;
import java.util.*;

@Service
public class SeedQualityReportService {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    private final SeedIdempotency idem;
    private final SeedWorkflow workflow;
    private final SeedTaskRouting routing;
    private final ObjectMapper json;
    private final SeedApprovalNotice approvalNotices;
    public SeedQualityReportService(JdbcTemplate jdbc,SeedAccess access,SeedIdempotency idem,SeedWorkflow workflow,SeedTaskRouting routing,ObjectMapper json,SeedApprovalNotice approvalNotices){
        this.jdbc=jdbc;this.access=access;this.idem=idem;this.workflow=workflow;this.routing=routing;this.json=json;this.approvalNotices=approvalNotices;
    }
    public record Measurement(long standardItemId,String value,String unit){}
    public record Report(int expectedVersion,long taskId,int taskVersion,long standardId,String reportNo,String sampleNo,LocalDateTime testedAt,List<Measurement> items,long reviewerDeptId,String draftExecutionId){}
    private record Evaluated(long id,BigDecimal value,String unit,String result){}
    public String submit(String key,long batchId,Report b){
        if(b==null||batchId<=0||b.taskId()<=0||b.standardId()<=0||!valid(b.reportNo())||!valid(b.sampleNo())||b.testedAt()==null||b.testedAt().isAfter(LocalDateTime.now())||b.items()==null||b.items().isEmpty()||b.items().size()>100)
            throw new IllegalArgumentException("INVALID_INPUT");
        var a=access.require("report:submit");
        return idem.execute("report:submit",key,encode(List.of(batchId,b)),()->{
            var task=jdbc.queryForMap("SELECT assignee_id,candidate_dept_id,candidate_role FROM seed_task WHERE tenant_id=? AND id=? AND biz_type='processing_batch' AND biz_id=? AND action='report:submit'",a.tenantId(),b.taskId(),batchId);
            if(!Objects.equals(task.get("assignee_id"),a.userId())||!Objects.equals(task.get("candidate_dept_id"),a.deptId())||!a.roles().contains(task.get("candidate_role")))
                throw new org.springframework.security.access.AccessDeniedException("Task unavailable");
        },()->{
            var batch=jdbc.queryForMap("SELECT status,version,variety_id,dept_id,processed_at FROM seed_processing_batch WHERE tenant_id=? AND id=? FOR UPDATE",a.tenantId(),batchId);
            SeedRules.version(((Number)batch.get("version")).intValue(),b.expectedVersion());
            if(!"PENDING_TEST".equals(batch.get("status"))) throw new IllegalArgumentException("STATE_CONFLICT");
            String crop=jdbc.queryForObject("SELECT crop FROM seed_variety WHERE tenant_id=? AND id=?",String.class,a.tenantId(),batch.get("variety_id"));
            Integer applicable=jdbc.queryForObject("SELECT COUNT(*) FROM seed_quality_standard WHERE tenant_id=? AND id=? AND status='ACTIVE' AND crop=? AND effective_date<=? AND (expiry_date IS NULL OR expiry_date>=?)",Integer.class,a.tenantId(),b.standardId(),crop,java.sql.Date.valueOf(b.testedAt().toLocalDate()),java.sql.Date.valueOf(b.testedAt().toLocalDate()));
            if(!Objects.equals(applicable,1)) throw new IllegalArgumentException("STANDARD_INVALID");
            var definitions=jdbc.queryForList("SELECT id,metric_name,metric_code,unit,min_value,max_value,CAST(required AS UNSIGNED) AS mandatory FROM seed_quality_standard_item WHERE tenant_id=? AND standard_id=?",a.tenantId(),b.standardId());
            Map<Long,Measurement> supplied=new HashMap<>();
            for(Measurement m:b.items()){
                if(m==null||supplied.putIfAbsent(m.standardItemId(),m)!=null) throw new IllegalArgumentException("INVALID_INPUT");
            }
            List<Evaluated> evaluated=new ArrayList<>();
            boolean passed=true;
            if(definitions.isEmpty()) throw new IllegalArgumentException("STANDARD_INVALID");
            for(var d:definitions){
                long id=((Number)d.get("id")).longValue();
                var m=supplied.remove(id);
                if(m==null){
                    if(((Number)d.get("mandatory")).intValue()!=0) throw new IllegalArgumentException("STANDARD_INVALID");
                    continue;
                }
                if(!Objects.equals(d.get("unit"),m.unit())) throw new IllegalArgumentException("STANDARD_INVALID");
                BigDecimal value=SeedQualityStandardService.metric(m.value()),min=(BigDecimal)d.get("min_value"),max=(BigDecimal)d.get("max_value");
                boolean ok=(min==null||value.compareTo(min)>=0)&&(max==null||value.compareTo(max)<=0);
                passed&=ok;
                evaluated.add(new Evaluated(id,value,m.unit(),ok?"PASS":"FAIL"));
            }
            if(!supplied.isEmpty()||evaluated.isEmpty()) throw new IllegalArgumentException("STANDARD_INVALID");
            String result=passed?"PASS":"FAIL";
            var previous=jdbc.queryForList("SELECT id,revision,status FROM seed_quality_report WHERE tenant_id=? AND batch_id=? ORDER BY revision DESC LIMIT 1",a.tenantId(),batchId);
            Long prior=previous.isEmpty()?null:((Number)previous.get(0).get("id")).longValue();
            int revision=previous.isEmpty()?1:((Number)previous.get(0).get("revision")).intValue()+1;
            if(!previous.isEmpty()&&!Set.of("RETURNED","REJECTED").contains(previous.get(0).get("status"))) throw new IllegalArgumentException("STATE_CONFLICT");
            long reviewerDept=routing.resolve("report:submit",b.reviewerDeptId(),"seed_quality_reviewer","report:review");
            var holder=new GeneratedKeyHolder();
            jdbc.update(c->{var ps=c.prepareStatement("INSERT INTO seed_quality_report(tenant_id,dept_id,creator,report_no,batch_id,standard_id,revision,previous_report_id,sample_no,tested_at,tester_id,status,rule_result) VALUES(?,?,?,?,?,?,?,?,?,?,?,'PENDING_REVIEW',?)",Statement.RETURN_GENERATED_KEYS);
                Object[] args={a.tenantId(),a.deptId(),Long.toString(a.userId()),b.reportNo(),batchId,b.standardId(),revision,prior,b.sampleNo(),java.sql.Timestamp.valueOf(b.testedAt()),a.userId(),result};
                for(int i=0;i<args.length;i++)ps.setObject(i+1,args[i]);return ps;},holder);
            long id=Objects.requireNonNull(holder.getKey()).longValue();
            for(Evaluated e:evaluated) jdbc.update("INSERT INTO seed_quality_item(tenant_id,dept_id,creator,report_id,standard_item_id,measured_value,unit,rule_result) VALUES(?,?,?,?,?,?,?,?)",a.tenantId(),a.deptId(),Long.toString(a.userId()),id,e.id(),e.value(),e.unit(),e.result());
            int n=jdbc.update("UPDATE seed_processing_batch SET status='PENDING_REVIEW',version=version+1,updater=? WHERE tenant_id=? AND id=? AND version=?",Long.toString(a.userId()),a.tenantId(),batchId,b.expectedVersion());
            if(n!=1) throw new IllegalArgumentException("VERSION_CONFLICT");
            workflow.finish("report:submit",b.taskId(),b.taskVersion(),"processing_batch",batchId);
            workflow.history("report:submit",((Number)batch.get("dept_id")).longValue(),"processing_batch",batchId,"submit_report","PENDING_TEST","PENDING_REVIEW",null);
            long event=workflow.history("report:submit",a.deptId(),"report",id,"submit",null,"PENDING_REVIEW",null);
            workflow.enqueue("report:submit",event,"report",id,"report:review","seed_quality_reviewer",reviewerDept);
            if(b.draftExecutionId()!=null&&!b.draftExecutionId().isBlank()){
                long executionId;
                try{executionId=Long.parseLong(b.draftExecutionId());}catch(NumberFormatException e){throw new IllegalArgumentException("INVALID_INPUT");}
                var snapshots=jdbc.queryForList("SELECT d.fields_json FROM seed_assistant_draft_snapshot d JOIN seed_assistant_execution e ON e.id=d.execution_id WHERE d.execution_id=? AND d.skill='inspection' AND d.business_id=? AND d.task_id=? AND e.tenant_id=? AND e.actor_id=? AND e.dept_id=? AND e.status='SUCCEEDED' AND e.operation='draft' FOR UPDATE",executionId,batchId,b.taskId(),a.tenantId(),a.userId(),a.deptId());
                if(snapshots.size()!=1)throw new org.springframework.security.access.AccessDeniedException("Draft unavailable");
                try{
                    var original=json.readTree(String.valueOf(snapshots.get(0).get("fields_json")));
                    var comparison=json.createObjectNode();
                    for(String field:List.of("reportNo","sampleNo","testedAt")){
                        var node=original.get(field);
                        if(node==null||!node.isTextual()||node.asText().isBlank()){comparison.put(field,"NOT_EXTRACTED");continue;}
                        boolean equal;
                        if("testedAt".equals(field)){try{equal=LocalDateTime.parse(node.asText()).equals(b.testedAt());}catch(java.time.format.DateTimeParseException ignored){equal=false;}}
                        else equal=Objects.equals(node.asText(),"reportNo".equals(field)?b.reportNo():b.sampleNo());
                        comparison.put(field,equal?"UNCHANGED":"CHANGED");
                    }
                    var rows=comparison.putArray("measurements");
                    var matched=new HashSet<Long>();
                    for(var metric:original.path("measurements")){
                        var row=rows.addObject();
                        String name=metric.path("name").asText(),unit=metric.path("unit").asText();
                        var candidates=definitions.stream().filter(d->(name.equals(d.get("metric_name"))||name.equals(d.get("metric_code")))&&unit.equals(d.get("unit"))).toList();
                        if(candidates.size()!=1){row.put("status","UNMATCHED");continue;}
                        long metricId=((Number)candidates.get(0).get("id")).longValue();
                        row.put("standardItemId",Long.toString(metricId));
                        if(!matched.add(metricId)){row.put("status","DUPLICATE");continue;}
                        var finalValue=evaluated.stream().filter(e->e.id()==metricId).findFirst();
                        if(finalValue.isEmpty()){row.put("status","REMOVED");continue;}
                        boolean equal;
                        try{equal=new BigDecimal(metric.path("value").asText()).compareTo(finalValue.get().value())==0;}catch(NumberFormatException ignored){equal=false;}
                        row.put("status",equal?"UNCHANGED":"CHANGED");
                    }
                    comparison.put("unmappedFinalMetrics",evaluated.stream().filter(e->!matched.contains(e.id())).count());
                    jdbc.update("INSERT INTO seed_assistant_inspection_outcome(execution_id,report_id,tenant_id,comparison_json) VALUES(?,?,?,?)",executionId,id,a.tenantId(),json.writeValueAsString(comparison));
                }catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new IllegalArgumentException("INVALID_INPUT",e);}
            }
            return Long.toString(id);
        });
    }
    private static boolean valid(String s){return s!=null&&!s.isBlank()&&s.length()<=64;}
    private String encode(Object value){
        try{return json.writeValueAsString(value);}catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new IllegalArgumentException("INVALID_INPUT",e);}
    }

    public record Review(int expectedVersion,long taskId,int taskVersion,String decision,String reason,long nextDeptId){}
    public String review(String key,long id,Review b){
        if(b==null||id<=0||b.taskId()<=0||b.decision()==null||!Set.of("approve","return","reject").contains(b.decision())||
            (!"approve".equals(b.decision())&&(b.reason()==null||b.reason().isBlank()))) throw new IllegalArgumentException("INVALID_INPUT");
        var a=access.require("report:review");
        return idem.execute("report:review",key,encode(List.of(id,b)),()->{
            var t=jdbc.queryForMap("SELECT assignee_id,candidate_dept_id,candidate_role FROM seed_task WHERE tenant_id=? AND id=? AND biz_type='report' AND biz_id=? AND action='report:review'",a.tenantId(),b.taskId(),id);
            if(!Objects.equals(t.get("assignee_id"),a.userId())||!Objects.equals(t.get("candidate_dept_id"),a.deptId())||!a.roles().contains(t.get("candidate_role"))) throw new org.springframework.security.access.AccessDeniedException("Task unavailable");
        },()->{
            Long batchId=jdbc.queryForObject("SELECT batch_id FROM seed_quality_report WHERE tenant_id=? AND id=?",Long.class,a.tenantId(),id);
            var batch=jdbc.queryForMap("SELECT status,output_qty,dept_id FROM seed_processing_batch WHERE tenant_id=? AND id=? FOR UPDATE",a.tenantId(),batchId);
            var report=jdbc.queryForMap("SELECT * FROM seed_quality_report WHERE tenant_id=? AND id=? FOR UPDATE",a.tenantId(),id);
            if(!"PENDING_REVIEW".equals(batch.get("status"))) throw new IllegalArgumentException("STATE_CONFLICT");
            SeedRules.version(((Number)report.get("version")).intValue(),b.expectedVersion());
            long tester=((Number)report.get("tester_id")).longValue();
            SeedRules.independentReview(tester,a.userId());
            SeedRules.qualityDecision("PASS".equals(report.get("rule_result")),b.decision());
            String next=SeedRules.transition("report",(String)report.get("status"),b.decision());
            String batchNext=switch(b.decision()){case "approve"->"RELEASED";case "reject"->"QUARANTINED";default->"PENDING_TEST";};
            String action=switch(b.decision()){case "approve"->"receipt:confirm";case "reject"->"exception:handle";default->"report:submit";};
            String role="approve".equals(b.decision())?"seed_warehouse_operator":"seed_quality_operator";
            long dept=routing.resolve("report:review",b.nextDeptId(),role,action);
            jdbc.update("INSERT INTO seed_approval(tenant_id,dept_id,creator,biz_type,biz_id,submission_revision,submitter_id,reviewer_id,decision,reason,reviewed_at) VALUES(?,?,?,'report',?,?,?,?,?,?,CURRENT_TIMESTAMP)",a.tenantId(),a.deptId(),Long.toString(a.userId()),id,report.get("revision"),tester,a.userId(),b.decision(),b.reason());
            int n=jdbc.update("UPDATE seed_quality_report SET status=?,version=version+1,updater=? WHERE tenant_id=? AND id=? AND version=?",next,Long.toString(a.userId()),a.tenantId(),id,b.expectedVersion());
            if(n!=1) throw new IllegalArgumentException("VERSION_CONFLICT");
            jdbc.update("UPDATE seed_processing_batch SET status=?,version=version+1,updater=? WHERE tenant_id=? AND id=?",batchNext,Long.toString(a.userId()),a.tenantId(),batchId);
            workflow.finish("report:review",b.taskId(),b.taskVersion(),"report",id);
            long approvalEvent=workflow.history("report:review",a.deptId(),"report",id,b.decision(),"PENDING_REVIEW",next,b.reason());
            approvalNotices.enqueueReport(a.tenantId(),approvalEvent,((Number)report.get("dept_id")).longValue(),tester,id,((Number)report.get("revision")).intValue(),b.decision());
            long event=workflow.history("report:review",((Number)batch.get("dept_id")).longValue(),"processing_batch",batchId,b.decision(),"PENDING_REVIEW",batchNext,b.reason());
            if("return".equals(b.decision())){
                workflow.enqueue("report:review",event,"processing_batch",batchId,action,role,dept);
            }else{
                var holder=new GeneratedKeyHolder();
                boolean release="approve".equals(b.decision());
                jdbc.update(c->{var ps=c.prepareStatement(release?
                    "INSERT INTO seed_quality_release(tenant_id,dept_id,creator,batch_id,report_id,released_qty,unit,reviewer_id,released_at,status) VALUES(?,?,?,?,?,?,'kg',?,CURRENT_TIMESTAMP,'ACTIVE')":
                    "INSERT INTO seed_quality_exception(tenant_id,dept_id,creator,batch_id,report_id,reason,owner_id,status) VALUES(?,?,?,?,?,?,?,'OPEN')",Statement.RETURN_GENERATED_KEYS);
                    Object[] args={a.tenantId(),a.deptId(),Long.toString(a.userId()),batchId,id,release?batch.get("output_qty"):b.reason(),a.userId()};
                    for(int i=0;i<args.length;i++)ps.setObject(i+1,args[i]);return ps;},holder);
                long target=Objects.requireNonNull(holder.getKey()).longValue();
                String type=release?"release":"exception";
                long created=workflow.history("report:review",a.deptId(),type,target,"create",null,release?"ACTIVE":"OPEN",b.reason());
                workflow.enqueue("report:review",created,type,target,action,role,dept);
            }
            return Long.toString(id);
        });
    }

}