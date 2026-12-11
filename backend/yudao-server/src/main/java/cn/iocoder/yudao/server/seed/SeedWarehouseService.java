package cn.iocoder.yudao.server.seed;
import org.springframework.stereotype.Service;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.math.BigDecimal;
import java.sql.Statement;
import java.util.*;

@Service
public class SeedWarehouseService {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    private final SeedIdempotency idem;
    private final SeedWorkflow workflow;
    private final ObjectMapper json;
    public SeedWarehouseService(JdbcTemplate jdbc,SeedAccess access,SeedIdempotency idem,SeedWorkflow workflow,ObjectMapper json){
        this.jdbc=jdbc;this.access=access;this.idem=idem;this.workflow=workflow;this.json=json;
    }
    public record Warehouse(String code,String name,String address){}
    public record Receipt(int expectedVersion,long taskId,int taskVersion,long warehouseId,String receiptNo,String qty,String draftExecutionId){}
    private long insert(String sql,Object... args){
        var holder=new GeneratedKeyHolder();
        jdbc.update(c->{var ps=c.prepareStatement(sql,Statement.RETURN_GENERATED_KEYS);
            for(int i=0;i<args.length;i++)ps.setObject(i+1,args[i]);return ps;},holder);
        return Objects.requireNonNull(holder.getKey()).longValue();
    }
    public String create(String key,Warehouse b){
        if(b==null||!valid(b.code(),64)||!valid(b.name(),128)||(b.address()!=null&&b.address().length()>255)) throw new IllegalArgumentException("INVALID_INPUT");
        var a=access.require("warehouse:write");
        return idem.execute("warehouse:write",key,encode(b),()->access.require("warehouse:write"),()->{
            long id=insert("INSERT INTO seed_warehouse(tenant_id,dept_id,creator,code,name,address,status) VALUES(?,?,?,?,?,?,'ACTIVE')",a.tenantId(),a.deptId(),Long.toString(a.userId()),b.code(),b.name(),b.address());
            workflow.history("warehouse:write",a.deptId(),"warehouse",id,"create",null,"ACTIVE",null);
            return Long.toString(id);
        });
    }
    public String receive(String key,long releaseId,Receipt b){
        if(b==null||releaseId<=0||b.taskId()<=0||b.warehouseId()<=0||!valid(b.receiptNo(),64)) throw new IllegalArgumentException("INVALID_INPUT");
        BigDecimal qty=SeedRules.quantity(b.qty(),true);
        var a=access.require("receipt:confirm");
        return idem.execute("receipt:confirm",key,encode(List.of(releaseId,b)),()->{
            var t=jdbc.queryForMap("SELECT assignee_id,candidate_dept_id,candidate_role FROM seed_task WHERE tenant_id=? AND id=? AND biz_type='release' AND biz_id=? AND action='receipt:confirm'",a.tenantId(),b.taskId(),releaseId);
            if(!Objects.equals(t.get("assignee_id"),a.userId())||!Objects.equals(t.get("candidate_dept_id"),a.deptId())||!a.roles().contains(t.get("candidate_role"))) throw new org.springframework.security.access.AccessDeniedException("Task unavailable");
            Long dept=jdbc.queryForObject("SELECT dept_id FROM seed_warehouse WHERE tenant_id=? AND id=?",Long.class,a.tenantId(),b.warehouseId());
            access.requireOwnDepartment(a,a.tenantId(),Objects.requireNonNull(dept));
        },()->{
            Long batchId=jdbc.queryForObject("SELECT batch_id FROM seed_quality_release WHERE tenant_id=? AND id=?",Long.class,a.tenantId(),releaseId);
            var batch=jdbc.queryForMap("SELECT status,dept_id FROM seed_processing_batch WHERE tenant_id=? AND id=? FOR UPDATE",a.tenantId(),batchId);
            if(!"RELEASED".equals(batch.get("status"))) throw new IllegalArgumentException("STATE_CONFLICT");
            var release=jdbc.queryForMap("SELECT * FROM seed_quality_release WHERE tenant_id=? AND id=? FOR UPDATE",a.tenantId(),releaseId);
            SeedRules.version(((Number)release.get("version")).intValue(),b.expectedVersion());
            String old=(String)release.get("status");
            if(!Set.of("ACTIVE","PARTIAL").contains(old)) throw new IllegalArgumentException("STATE_CONFLICT");
            var warehouse=jdbc.queryForMap("SELECT dept_id,status FROM seed_warehouse WHERE tenant_id=? AND id=? FOR UPDATE",a.tenantId(),b.warehouseId());
            access.requireOwnDepartment(a,a.tenantId(),((Number)warehouse.get("dept_id")).longValue());
            if(!"ACTIVE".equals(warehouse.get("status"))) throw new IllegalArgumentException("STATE_CONFLICT");
            BigDecimal received=jdbc.queryForObject("SELECT COALESCE(SUM(qty),0) FROM seed_receipt WHERE tenant_id=? AND release_id=?",BigDecimal.class,a.tenantId(),releaseId);
            BigDecimal remaining=((BigDecimal)release.get("released_qty")).subtract(Objects.requireNonNull(received)).subtract(qty);
            if(remaining.signum()<0) throw new IllegalArgumentException("QUANTITY_EXCEEDED");
            long receipt=insert("INSERT INTO seed_receipt(tenant_id,dept_id,creator,receipt_no,release_id,warehouse_id,qty,unit,received_at,operator_id) VALUES(?,?,?,?,?,?,?,'kg',CURRENT_TIMESTAMP,?)",a.tenantId(),a.deptId(),Long.toString(a.userId()),b.receiptNo(),releaseId,b.warehouseId(),qty,a.userId());
            var lots=jdbc.queryForList("SELECT id,on_hand FROM seed_inventory_lot WHERE tenant_id=? AND warehouse_id=? AND processing_batch_id=? AND unit='kg' FOR UPDATE",a.tenantId(),b.warehouseId(),batchId);
            long lot; BigDecimal balance;
            if(lots.isEmpty()){
                balance=qty;
                lot=insert("INSERT INTO seed_inventory_lot(tenant_id,dept_id,creator,warehouse_id,processing_batch_id,unit,on_hand,reserved,status) VALUES(?,?,?,?,?,'kg',?,0,'ACTIVE')",a.tenantId(),a.deptId(),Long.toString(a.userId()),b.warehouseId(),batchId,qty);
            }else{
                lot=((Number)lots.get(0).get("id")).longValue();
                balance=((BigDecimal)lots.get(0).get("on_hand")).add(qty);
                jdbc.update("UPDATE seed_inventory_lot SET on_hand=?,version=version+1,updater=? WHERE tenant_id=? AND id=?",balance,Long.toString(a.userId()),a.tenantId(),lot);
            }
            jdbc.update("INSERT INTO seed_stock_transaction(tenant_id,dept_id,creator,lot_id,source_type,source_id,delta_qty,balance_after,occurred_at,operator_id) VALUES(?,?,?,?,'receipt',?,?,?,CURRENT_TIMESTAMP,?)",a.tenantId(),a.deptId(),Long.toString(a.userId()),lot,receipt,qty,balance,a.userId());
            boolean complete=remaining.signum()==0;
            String next=complete?"RECEIVED":"PARTIAL";
            int n=jdbc.update("UPDATE seed_quality_release SET status=?,version=version+1,updater=? WHERE tenant_id=? AND id=? AND version=?",next,Long.toString(a.userId()),a.tenantId(),releaseId,b.expectedVersion());
            if(n!=1) throw new IllegalArgumentException("VERSION_CONFLICT");
            workflow.finish("receipt:confirm",b.taskId(),b.taskVersion(),"release",releaseId);
            long event=workflow.history("receipt:confirm",((Number)release.get("dept_id")).longValue(),"release",releaseId,"receive",old,next,null);
            if(!complete) workflow.enqueue("receipt:confirm",event,"release",releaseId,"receipt:confirm","seed_warehouse_operator",a.deptId());
            else{
                jdbc.update("UPDATE seed_processing_batch SET status='STORED',version=version+1,updater=? WHERE tenant_id=? AND id=?",Long.toString(a.userId()),a.tenantId(),batchId);
                workflow.history("receipt:confirm",((Number)batch.get("dept_id")).longValue(),"processing_batch",batchId,"store","RELEASED","STORED",null);
            }
            if(b.draftExecutionId()!=null&&!b.draftExecutionId().isBlank()){
                long executionId;
                try{executionId=Long.parseLong(b.draftExecutionId());}catch(NumberFormatException e){throw new IllegalArgumentException("INVALID_INPUT");}
                var snapshots=jdbc.queryForList("SELECT d.fields_json FROM seed_assistant_draft_snapshot d JOIN seed_assistant_execution e ON e.id=d.execution_id WHERE d.execution_id=? AND d.skill='receipt' AND d.business_id=? AND d.task_id=? AND e.tenant_id=? AND e.actor_id=? AND e.dept_id=? AND e.status='SUCCEEDED' AND e.operation='draft' FOR UPDATE",executionId,releaseId,b.taskId(),a.tenantId(),a.userId(),a.deptId());
                if(snapshots.size()!=1)throw new org.springframework.security.access.AccessDeniedException("Draft unavailable");
                try{
                    var original=json.readTree(String.valueOf(snapshots.get(0).get("fields_json")));
                    var comparison=json.createObjectNode();
                    var master=jdbc.queryForMap("SELECT name,code FROM seed_warehouse WHERE tenant_id=? AND id=?",a.tenantId(),b.warehouseId());
                    for(String field:List.of("receiptNo","qty","warehouseName")){
                        var node=original.get(field);
                        if(node==null||!node.isTextual()||node.asText().isBlank()){comparison.put(field,"NOT_EXTRACTED");continue;}
                        boolean equal;
                        if("qty".equals(field)){
                            try{equal=new BigDecimal(node.asText()).compareTo(qty)==0;}catch(NumberFormatException ignored){equal=false;}
                        }else if("warehouseName".equals(field)){
                            equal=Objects.equals(node.asText().trim(),master.get("name"))||Objects.equals(node.asText().trim(),master.get("code"));
                        }else equal=Objects.equals(node.asText(),b.receiptNo());
                        comparison.put(field,equal?"UNCHANGED":"CHANGED");
                    }
                    jdbc.update("INSERT INTO seed_assistant_receipt_outcome(execution_id,receipt_id,tenant_id,comparison_json) VALUES(?,?,?,?)",executionId,receipt,a.tenantId(),json.writeValueAsString(comparison));
                }catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new IllegalArgumentException("INVALID_INPUT",e);}
            }
            return Long.toString(receipt);
        });
    }
    private static boolean valid(String s,int max){return s!=null&&!s.isBlank()&&s.length()<=max;}
    private String encode(Object v){try{return json.writeValueAsString(v);}catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new IllegalArgumentException("INVALID_INPUT",e);}}
}
