package cn.iocoder.yudao.server.seed;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Service;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.time.LocalDate;
import java.sql.Statement;
import java.util.Objects;

@Service
public class SeedProductionService {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    private final SeedIdempotency idem;
    private final SeedWorkflow workflow;
    private final ObjectMapper json;
    private final SeedTaskRouting routing;
    private final SeedApprovalNotice approvalNotices;
    public SeedProductionService(JdbcTemplate jdbc,SeedAccess access,SeedIdempotency idem,SeedWorkflow workflow,ObjectMapper json,SeedTaskRouting routing,SeedApprovalNotice approvalNotices){
        this.jdbc=jdbc;this.access=access;this.idem=idem;this.workflow=workflow;this.json=json;this.routing=routing;this.approvalNotices=approvalNotices;
    }
    public record Plan(String planNo,long varietyId,long siteId,String quantity,LocalDate startDate,LocalDate endDate,String draftExecutionId){}
    public String create(String key,Plan body){
        if(body==null||body.planNo()==null||body.planNo().isBlank()||body.planNo().length()>64||body.varietyId()<=0||body.siteId()<=0||body.startDate()==null||body.endDate()==null||body.endDate().isBefore(body.startDate()))
            throw new IllegalArgumentException("INVALID_INPUT");
        var qty=SeedRules.quantity(body.quantity(),true);
        var actor=access.require("plan:write");
        String payload;
        try{payload=json.writeValueAsString(body);}catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new IllegalArgumentException("INVALID_INPUT",e);}
        return idem.execute("plan:write",key,payload,()->access.require("plan:write"),()->{
            for(String table:new String[]{"seed_variety","seed_site"}){
                long id=table.equals("seed_variety")?body.varietyId():body.siteId();
                var row=jdbc.queryForMap("SELECT status FROM "+table+" WHERE tenant_id=? AND id=? FOR UPDATE",actor.tenantId(),id);
                if(!"ACTIVE".equals(row.get("status"))) throw new IllegalArgumentException("STATE_CONFLICT");
            }
            var holder=new GeneratedKeyHolder();
            jdbc.update(c->{var ps=c.prepareStatement("INSERT INTO seed_production_plan(tenant_id,dept_id,creator,plan_no,variety_id,site_id,planned_qty,unit,owner_id,start_date,end_date,status,revision) VALUES(?,?,?,?,?,?,?,'kg',?,?,?,'DRAFT',0)",Statement.RETURN_GENERATED_KEYS);
                Object[] args={actor.tenantId(),actor.deptId(),Long.toString(actor.userId()),body.planNo(),body.varietyId(),body.siteId(),qty,actor.userId(),java.sql.Date.valueOf(body.startDate()),java.sql.Date.valueOf(body.endDate())};
                for(int i=0;i<args.length;i++)ps.setObject(i+1,args[i]);return ps;},holder);
            long id=Objects.requireNonNull(holder.getKey()).longValue();
            workflow.history("plan:write",actor.deptId(),"plan",id,"create",null,"DRAFT",null);
            if(body.draftExecutionId()!=null&&!body.draftExecutionId().isBlank()){
                long executionId;
                try{executionId=Long.parseLong(body.draftExecutionId());}catch(NumberFormatException e){throw new IllegalArgumentException("INVALID_INPUT");}
                var snapshots=jdbc.queryForList("SELECT d.fields_json FROM seed_assistant_draft_snapshot d JOIN seed_assistant_execution e ON e.id=d.execution_id WHERE d.execution_id=? AND d.skill='production' AND d.business_id IS NULL AND d.task_id IS NULL AND e.tenant_id=? AND e.actor_id=? AND e.dept_id=? AND e.status='SUCCEEDED' AND e.operation='draft' FOR UPDATE",executionId,actor.tenantId(),actor.userId(),actor.deptId());
                if(snapshots.size()!=1)throw new org.springframework.security.access.AccessDeniedException("Draft unavailable");
                try{
                    var original=json.readTree(String.valueOf(snapshots.get(0).get("fields_json")));
                    var comparison=json.createObjectNode();
                    String[] keys={"planNo","quantity","startDate","endDate","varietyName","siteName"};
                    String[] values={body.planNo(),qty.toPlainString(),body.startDate().toString(),body.endDate().toString()};
                    for(int i=0;i<keys.length;i++){
                        var node=original.get(keys[i]);
                        if(node==null||!node.isTextual()||node.asText().isBlank()){comparison.put(keys[i],"NOT_EXTRACTED");continue;}
                        boolean equal;
                        if(i>=4){
                            String table=i==4?"seed_variety":"seed_site";
                            long master=i==4?body.varietyId():body.siteId();
                            var row=jdbc.queryForMap("SELECT name,code FROM "+table+" WHERE tenant_id=? AND id=?",actor.tenantId(),master);
                            equal=Objects.equals(node.asText().trim(),row.get("name"))||Objects.equals(node.asText().trim(),row.get("code"));
                        }else if(i==1){
                            try{equal=new java.math.BigDecimal(node.asText()).compareTo(qty)==0;}catch(NumberFormatException ignored){equal=false;}
                        }else equal=Objects.equals(node.asText(),values[i]);
                        comparison.put(keys[i],equal?"UNCHANGED":"CHANGED");
                    }
                    jdbc.update("INSERT INTO seed_assistant_plan_outcome(execution_id,plan_id,tenant_id,comparison_json) VALUES(?,?,?,?)",executionId,id,actor.tenantId(),json.writeValueAsString(comparison));
                }catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new IllegalArgumentException("INVALID_INPUT",e);}
            }
            return Long.toString(id);
        });
    }

    public record Submit(int expectedVersion,long reviewerDeptId){}
    public String submit(String key,long id,Submit body){
        if(body==null||id<=0||body.reviewerDeptId()<=0) throw new IllegalArgumentException("INVALID_INPUT");
        var actor=access.require("plan:submit");
        return idem.execute("plan:submit",key,encode(java.util.List.of(id,body)),
            ()->ownPlan(actor,id),()->{
            var row=jdbc.queryForMap("SELECT * FROM seed_production_plan WHERE tenant_id=? AND id=? FOR UPDATE",actor.tenantId(),id);
            access.requireOwnDepartment(actor,actor.tenantId(),number(row,"dept_id"));
            SeedRules.version(((Number)row.get("version")).intValue(),body.expectedVersion());
            String old=(String)row.get("status");
            String next=SeedRules.transition("plan",old,"submit");
            for(String table:new String[]{"seed_variety","seed_site"}){
                long master=number(row,table.equals("seed_variety")?"variety_id":"site_id");
                if(!"ACTIVE".equals(jdbc.queryForObject("SELECT status FROM "+table+" WHERE tenant_id=? AND id=? FOR UPDATE",String.class,actor.tenantId(),master)))
                    throw new IllegalArgumentException("STATE_CONFLICT");
            }
            long dept=routing.resolve("plan:submit",body.reviewerDeptId(),"seed_production_reviewer","plan:review");
            int revision=((Number)row.get("revision")).intValue()+1;
            var snapshot=new java.util.LinkedHashMap<String,Object>();
            for(String field:new String[]{"id","plan_no","variety_id","site_id","planned_qty","unit","owner_id","start_date","end_date","dept_id"})
                snapshot.put(field,Objects.toString(row.get(field),null));
            snapshot.put("revision",revision);
            jdbc.update("INSERT INTO seed_plan_submission(tenant_id,dept_id,creator,plan_id,revision,submitter_id,snapshot_json) VALUES(?,?,?,?,?,?,?)",
                actor.tenantId(),actor.deptId(),Long.toString(actor.userId()),id,revision,actor.userId(),encode(snapshot));
            int n=jdbc.update("UPDATE seed_production_plan SET status=?,revision=?,version=version+1,updater=? WHERE tenant_id=? AND id=? AND version=?",
                next,revision,Long.toString(actor.userId()),actor.tenantId(),id,body.expectedVersion());
            if(n!=1) throw new IllegalArgumentException("VERSION_CONFLICT");
            long event=workflow.history("plan:submit",actor.deptId(),"plan",id,"submit",old,next,null);
            workflow.enqueue("plan:submit",event,"plan",id,"plan:review","seed_production_reviewer",dept);
            return Long.toString(id);
        });
    }
    private void ownPlan(SeedAccess.Actor actor,long id){
        Long dept=jdbc.queryForObject("SELECT dept_id FROM seed_production_plan WHERE tenant_id=? AND id=?",Long.class,actor.tenantId(),id);
        access.requireOwnDepartment(actor,actor.tenantId(),Objects.requireNonNull(dept));
    }
    private static long number(java.util.Map<String,Object> row,String key){return ((Number)row.get(key)).longValue();}
    private String encode(Object value){
        try{return json.writeValueAsString(value);}catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new IllegalArgumentException("INVALID_INPUT",e);}
    }


    public record Review(int expectedVersion,long taskId,int taskVersion,String decision,String reason){}
    public String review(String key,long id,Review body){
        if(body==null||id<=0||body.taskId()<=0||!("approve".equals(body.decision())||"return".equals(body.decision()))||
            ("return".equals(body.decision())&&(body.reason()==null||body.reason().isBlank())))
            throw new IllegalArgumentException("INVALID_INPUT");
        var actor=access.require("plan:review");
        return idem.execute("plan:review",key,encode(java.util.List.of(id,body)),()->{
            var task=jdbc.queryForMap("SELECT assignee_id,candidate_dept_id,candidate_role FROM seed_task WHERE tenant_id=? AND id=? AND biz_type='plan' AND biz_id=? AND action='plan:review'",actor.tenantId(),body.taskId(),id);
            if(!Objects.equals(task.get("assignee_id"),actor.userId())||!Objects.equals(task.get("candidate_dept_id"),actor.deptId())||!actor.roles().contains(task.get("candidate_role")))
                throw new org.springframework.security.access.AccessDeniedException("Task unavailable");
        },()->{
            var row=jdbc.queryForMap("SELECT * FROM seed_production_plan WHERE tenant_id=? AND id=? FOR UPDATE",actor.tenantId(),id);
            SeedRules.version(((Number)row.get("version")).intValue(),body.expectedVersion());
            String old=(String)row.get("status"),next=SeedRules.transition("plan",old,body.decision());
            int revision=((Number)row.get("revision")).intValue();
            long dept=number(row,"dept_id");
            Long submitter=jdbc.queryForObject("SELECT submitter_id FROM seed_plan_submission WHERE tenant_id=? AND plan_id=? AND revision=?",Long.class,actor.tenantId(),id,revision);
            SeedRules.independentReview(Objects.requireNonNull(submitter),actor.userId());
            if("APPROVED".equals(next)) routing.resolve("plan:review",dept,"seed_production_operator","harvest:complete");
            jdbc.update("INSERT INTO seed_approval(tenant_id,dept_id,creator,biz_type,biz_id,submission_revision,submitter_id,reviewer_id,decision,reason,reviewed_at) VALUES(?,?,?,'plan',?,?,?,?,?,?,CURRENT_TIMESTAMP)",
                actor.tenantId(),dept,Long.toString(actor.userId()),id,revision,submitter,actor.userId(),body.decision(),body.reason());
            int n=jdbc.update("UPDATE seed_production_plan SET status=?,version=version+1,updater=? WHERE tenant_id=? AND id=? AND version=?",next,Long.toString(actor.userId()),actor.tenantId(),id,body.expectedVersion());
            if(n!=1) throw new IllegalArgumentException("VERSION_CONFLICT");
            workflow.finish("plan:review",body.taskId(),body.taskVersion(),"plan",id);
            long event=workflow.history("plan:review",dept,"plan",id,body.decision(),old,next,body.reason());
            approvalNotices.enqueue(actor.tenantId(),event,dept,submitter,id,revision,body.decision());
            if("APPROVED".equals(next)) workflow.enqueue("plan:review",event,"plan",id,"harvest:complete","seed_production_operator",dept);
            return Long.toString(id);
        });
    }


    public record FieldRecord(String recordType,java.time.LocalDateTime occurredAt,String description){}
    public record Harvest(int expectedVersion,long taskId,int taskVersion,String batchNo,String quantity,LocalDate harvestDate,long processingDeptId,java.util.List<FieldRecord> fieldRecords,String draftExecutionId,java.util.List<Integer> draftRowMapping){}
    public String harvest(String key,long id,Harvest body){
        if(body==null||id<=0||body.taskId()<=0||body.processingDeptId()<=0||body.batchNo()==null||body.batchNo().isBlank()||body.batchNo().length()>64||body.harvestDate()==null||body.harvestDate().isAfter(LocalDate.now()))
            throw new IllegalArgumentException("INVALID_INPUT");
        if(body.fieldRecords()==null||body.fieldRecords().isEmpty()||body.fieldRecords().size()>200) throw new IllegalArgumentException("INVALID_INPUT");
        for(FieldRecord f:body.fieldRecords()){
            if(f==null||f.recordType()==null||f.recordType().isBlank()||f.recordType().length()>32||f.occurredAt()==null||f.occurredAt().toLocalDate().isAfter(body.harvestDate())||f.description()==null||f.description().isBlank()||f.description().length()>4000)
                throw new IllegalArgumentException("INVALID_INPUT");
        }
        var qty=SeedRules.quantity(body.quantity(),true);
        var actor=access.require("harvest:complete");
        return idem.execute("harvest:complete",key,encode(java.util.List.of(id,body)),()->{
            ownPlan(actor,id);
            var task=jdbc.queryForMap("SELECT assignee_id,candidate_dept_id,candidate_role FROM seed_task WHERE tenant_id=? AND id=? AND biz_type='plan' AND biz_id=? AND action='harvest:complete'",actor.tenantId(),body.taskId(),id);
            if(!Objects.equals(task.get("assignee_id"),actor.userId())||!Objects.equals(task.get("candidate_dept_id"),actor.deptId())||!actor.roles().contains(task.get("candidate_role")))
                throw new org.springframework.security.access.AccessDeniedException("Task unavailable");
        },()->{
            var row=jdbc.queryForMap("SELECT * FROM seed_production_plan WHERE tenant_id=? AND id=? FOR UPDATE",actor.tenantId(),id);
            access.requireOwnDepartment(actor,actor.tenantId(),number(row,"dept_id"));
            SeedRules.version(((Number)row.get("version")).intValue(),body.expectedVersion());
            String old=(String)row.get("status"),next=SeedRules.transition("plan",old,"complete_harvest");
            long dept=routing.resolve("harvest:complete",body.processingDeptId(),"seed_processing_operator","processing:complete");
            var holder=new GeneratedKeyHolder();
            jdbc.update(c->{var ps=c.prepareStatement("INSERT INTO seed_production_batch(tenant_id,dept_id,creator,batch_no,plan_id,harvest_qty,unit,harvest_date,status,owner_id) VALUES(?,?,?,?,?,?,'kg',?,'AVAILABLE',?)",Statement.RETURN_GENERATED_KEYS);
                Object[] args={actor.tenantId(),actor.deptId(),Long.toString(actor.userId()),body.batchNo(),id,qty,java.sql.Date.valueOf(body.harvestDate()),actor.userId()};
                for(int i=0;i<args.length;i++)ps.setObject(i+1,args[i]);return ps;},holder);
            long batchId=Objects.requireNonNull(holder.getKey()).longValue();
            for(FieldRecord f:body.fieldRecords()) jdbc.update("INSERT INTO seed_field_record(tenant_id,dept_id,creator,batch_id,record_type,occurred_at,description) VALUES(?,?,?,?,?,?,?)",actor.tenantId(),actor.deptId(),Long.toString(actor.userId()),batchId,f.recordType(),java.sql.Timestamp.valueOf(f.occurredAt()),f.description());
            int n=jdbc.update("UPDATE seed_production_plan SET status=?,version=version+1,updater=? WHERE tenant_id=? AND id=? AND version=?",next,Long.toString(actor.userId()),actor.tenantId(),id,body.expectedVersion());
            if(n!=1) throw new IllegalArgumentException("VERSION_CONFLICT");
            workflow.finish("harvest:complete",body.taskId(),body.taskVersion(),"plan",id);
            workflow.history("harvest:complete",actor.deptId(),"plan",id,"complete_harvest",old,next,null);
            long event=workflow.history("harvest:complete",actor.deptId(),"production_batch",batchId,"create",null,"AVAILABLE",null);
            workflow.enqueue("harvest:complete",event,"production_batch",batchId,"processing:complete","seed_processing_operator",dept);
            if(body.draftExecutionId()!=null&&!body.draftExecutionId().isBlank()){
                long executionId;
                try{executionId=Long.parseLong(body.draftExecutionId());}catch(NumberFormatException e){throw new IllegalArgumentException("INVALID_INPUT");}
                var snapshots=jdbc.queryForList("SELECT d.fields_json FROM seed_assistant_draft_snapshot d JOIN seed_assistant_execution e ON e.id=d.execution_id WHERE d.execution_id=? AND d.skill='field_records' AND d.business_id=? AND d.task_id=? AND e.tenant_id=? AND e.actor_id=? AND e.dept_id=? AND e.status='SUCCEEDED' AND e.operation='draft' FOR UPDATE",executionId,id,body.taskId(),actor.tenantId(),actor.userId(),actor.deptId());
                if(snapshots.size()!=1)throw new org.springframework.security.access.AccessDeniedException("Draft unavailable");
                try{
                    var original=json.readTree(String.valueOf(snapshots.get(0).get("fields_json"))).path("records");
                    var mapping=body.draftRowMapping();
                    if(!original.isArray()||original.size()>50||mapping==null||mapping.size()!=original.size())throw new IllegalArgumentException("INVALID_INPUT");
                    var used=new java.util.HashSet<Integer>();
                    var comparison=json.createObjectNode();
                    var rows=comparison.putArray("records");
                    for(int i=0;i<original.size();i++){
                        Integer index=mapping.get(i);
                        if(index==null||index< -1||index>=body.fieldRecords().size()||(index>=0&&!used.add(index)))throw new IllegalArgumentException("INVALID_INPUT");
                        var result=rows.addObject();
                        result.put("originalIndex",i);
                        if(index==-1){result.put("status","REMOVED");continue;}
                        result.put("status","RETAINED");
                        var f=body.fieldRecords().get(index);
                        String[] keys={"recordType","occurredAt","description"};
                        String[] values={f.recordType(),f.occurredAt().format(java.time.format.DateTimeFormatter.ISO_LOCAL_DATE_TIME),f.description()};
                        for(int j=0;j<keys.length;j++){
                            var node=original.get(i).get(keys[j]);
                            if(node==null||!node.isTextual()||node.asText().isBlank()){result.put(keys[j],"NOT_EXTRACTED");continue;}
                            boolean equal=Objects.equals(node.asText(),values[j]);
                            if(j==1){try{equal=java.time.LocalDateTime.parse(node.asText()).equals(f.occurredAt());}catch(java.time.format.DateTimeParseException ignored){equal=false;}}
                            result.put(keys[j],equal?"UNCHANGED":"CHANGED");
                        }
                    }
                    comparison.put("unmappedFinalRows",body.fieldRecords().size()-used.size());
                    jdbc.update("INSERT INTO seed_assistant_harvest_outcome(execution_id,production_batch_id,tenant_id,comparison_json) VALUES(?,?,?,?)",executionId,batchId,actor.tenantId(),json.writeValueAsString(comparison));
                }catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new IllegalArgumentException("INVALID_INPUT",e);}
            }
            return Long.toString(batchId);
        });
    }


    public record Edit(int expectedVersion,Plan plan){}
    public String edit(String key,long id,Edit request){
        if(request==null||id<=0||request.plan()==null) throw new IllegalArgumentException("INVALID_INPUT");
        Plan b=request.plan();
        if(b.planNo()==null||b.planNo().isBlank()||b.planNo().length()>64||b.varietyId()<=0||b.siteId()<=0||b.startDate()==null||b.endDate()==null||b.endDate().isBefore(b.startDate())) throw new IllegalArgumentException("INVALID_INPUT");
        var qty=SeedRules.quantity(b.quantity(),true);
        var a=access.require("plan:write");
        return idem.execute("plan:write",key,encode(java.util.List.of("edit",id,request)),()->ownPlan(a,id),()->{
            var row=jdbc.queryForMap("SELECT status,version,dept_id FROM seed_production_plan WHERE tenant_id=? AND id=? FOR UPDATE",a.tenantId(),id);
            access.requireOwnDepartment(a,a.tenantId(),number(row,"dept_id"));
            SeedRules.version(((Number)row.get("version")).intValue(),request.expectedVersion());
            String state=(String)row.get("status");
            if(!java.util.Set.of("DRAFT","RETURNED").contains(state)) throw new IllegalArgumentException("STATE_CONFLICT");
            for(String table:new String[]{"seed_variety","seed_site"}){
                long master=table.equals("seed_variety")?b.varietyId():b.siteId();
                if(!"ACTIVE".equals(jdbc.queryForObject("SELECT status FROM "+table+" WHERE tenant_id=? AND id=? FOR UPDATE",String.class,a.tenantId(),master))) throw new IllegalArgumentException("STATE_CONFLICT");
            }
            int n=jdbc.update("UPDATE seed_production_plan SET plan_no=?,variety_id=?,site_id=?,planned_qty=?,start_date=?,end_date=?,version=version+1,updater=? WHERE tenant_id=? AND id=? AND version=?",b.planNo(),b.varietyId(),b.siteId(),qty,java.sql.Date.valueOf(b.startDate()),java.sql.Date.valueOf(b.endDate()),Long.toString(a.userId()),a.tenantId(),id,request.expectedVersion());
            if(n!=1) throw new IllegalArgumentException("VERSION_CONFLICT");
            workflow.history("plan:write",a.deptId(),"plan",id,"edit",state,state,null);
            return Long.toString(id);
        });
    }
}
