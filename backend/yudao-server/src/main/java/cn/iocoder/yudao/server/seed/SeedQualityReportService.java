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
    public SeedQualityReportService(JdbcTemplate jdbc,SeedAccess access,SeedIdempotency idem,SeedWorkflow workflow,SeedTaskRouting routing,ObjectMapper json){
        this.jdbc=jdbc;this.access=access;this.idem=idem;this.workflow=workflow;this.routing=routing;this.json=json;
    }
    public record Measurement(long standardItemId,String value,String unit){}
    public record Report(int expectedVersion,long taskId,int taskVersion,long standardId,String reportNo,String sampleNo,LocalDateTime testedAt,List<Measurement> items,long reviewerDeptId){}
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
            var definitions=jdbc.queryForList("SELECT id,unit,min_value,max_value,CAST(required AS UNSIGNED) AS mandatory FROM seed_quality_standard_item WHERE tenant_id=? AND standard_id=?",a.tenantId(),b.standardId());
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
            return Long.toString(id);
        });
    }
    private static boolean valid(String s){return s!=null&&!s.isBlank()&&s.length()<=64;}
    private String encode(Object value){
        try{return json.writeValueAsString(value);}catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new IllegalArgumentException("INVALID_INPUT",e);}
    }
}
