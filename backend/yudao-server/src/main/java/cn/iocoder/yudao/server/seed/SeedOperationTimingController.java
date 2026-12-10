package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;
import org.springframework.security.access.AccessDeniedException;
import java.util.Set;
@RestController
@RequestMapping("/seed/operation-timing")
public class SeedOperationTimingController {
 private final SeedAccess access;
 private final JdbcTemplate jdbc;
 public SeedOperationTimingController(SeedAccess access,JdbcTemplate jdbc){this.access=access;this.jdbc=jdbc;}
 public record Sample(long processingBatchId,String mode,long elapsedMs){}
 @PostMapping
 public CommonResult<Boolean> record(@RequestBody Sample body){
  return CommonResult.success(SeedErrors.invoke(()->{
   var actor=access.require("processing:complete");
   if(body==null||body.mode()==null||!Set.of("MANUAL","AI_ASSISTED").contains(body.mode())||body.elapsedMs()<1||body.elapsedMs()>3600000)throw new IllegalArgumentException("INVALID_INPUT");
   var rows=jdbc.queryForList("SELECT id FROM seed_processing_batch WHERE tenant_id=? AND id=? AND dept_id=? AND creator=?",actor.tenantId(),body.processingBatchId(),actor.deptId(),Long.toString(actor.userId()));
   if(rows.size()!=1)throw new AccessDeniedException("Processing record unavailable");
   jdbc.update("INSERT INTO seed_operation_timing(tenant_id,actor_id,processing_batch_id,mode,elapsed_ms) VALUES(?,?,?,?,?) ON DUPLICATE KEY UPDATE id=id",actor.tenantId(),actor.userId(),body.processingBatchId(),body.mode(),body.elapsedMs());
   return true;
  }));
 }
 public record ReceiptSample(long receiptId,String mode,long elapsedMs){}
 @PostMapping("/receipt")
 public CommonResult<Boolean> receipt(@RequestBody ReceiptSample body){
  return CommonResult.success(SeedErrors.invoke(()->{
   var actor=access.require("receipt:confirm");
   if(body==null||body.mode()==null||!Set.of("MANUAL","AI_ASSISTED").contains(body.mode())||body.elapsedMs()<1||body.elapsedMs()>3600000)throw new IllegalArgumentException("INVALID_INPUT");
   var rows=jdbc.queryForList("SELECT id FROM seed_receipt WHERE tenant_id=? AND id=? AND dept_id=? AND operator_id=?",actor.tenantId(),body.receiptId(),actor.deptId(),actor.userId());
   if(rows.size()!=1)throw new AccessDeniedException("Receipt unavailable");
   jdbc.update("INSERT INTO seed_receipt_timing(tenant_id,actor_id,receipt_id,mode,elapsed_ms) VALUES(?,?,?,?,?) ON DUPLICATE KEY UPDATE id=id",actor.tenantId(),actor.userId(),body.receiptId(),body.mode(),body.elapsedMs());
   return true;
  }));
 }
 public record PlanSample(long planId,String mode,long elapsedMs){}
 @PostMapping("/plan")
 public CommonResult<Boolean> plan(@RequestBody PlanSample body){
  return CommonResult.success(SeedErrors.invoke(()->{
   var actor=access.require("plan:write");
   if(body==null||body.mode()==null||!Set.of("MANUAL","AI_ASSISTED").contains(body.mode())||body.elapsedMs()<1||body.elapsedMs()>3600000)throw new IllegalArgumentException("INVALID_INPUT");
   var rows=jdbc.queryForList("SELECT id FROM seed_production_plan WHERE tenant_id=? AND id=? AND dept_id=? AND creator=?",actor.tenantId(),body.planId(),actor.deptId(),Long.toString(actor.userId()));
   if(rows.size()!=1)throw new AccessDeniedException("Plan unavailable");
   jdbc.update("INSERT INTO seed_plan_timing(tenant_id,actor_id,plan_id,mode,elapsed_ms) VALUES(?,?,?,?,?) ON DUPLICATE KEY UPDATE id=id",actor.tenantId(),actor.userId(),body.planId(),body.mode(),body.elapsedMs());
   return true;
  }));
 }
 public record TaskSample(long recordId,String mode,long elapsedMs){}
 @PostMapping("/harvest")
 public CommonResult<Boolean> harvest(@RequestBody TaskSample body){return taskSample(body,"harvest:complete","seed_production_batch","seed_harvest_timing");}
 @PostMapping("/inspection")
 public CommonResult<Boolean> inspection(@RequestBody TaskSample body){return taskSample(body,"report:submit","seed_quality_report","seed_inspection_timing");}
 private CommonResult<Boolean> taskSample(TaskSample body,String permission,String table,String ledger){
  return CommonResult.success(SeedErrors.invoke(()->{
   var actor=access.require(permission);
   if(body==null||body.mode()==null||!Set.of("MANUAL","AI_ASSISTED").contains(body.mode())||body.elapsedMs()<1||body.elapsedMs()>3600000)throw new IllegalArgumentException("INVALID_INPUT");
   var rows=jdbc.queryForList("SELECT id FROM "+table+" WHERE tenant_id=? AND id=? AND dept_id=? AND creator=?",actor.tenantId(),body.recordId(),actor.deptId(),Long.toString(actor.userId()));
   if(rows.size()!=1)throw new AccessDeniedException("Business record unavailable");
   jdbc.update("INSERT INTO "+ledger+"(tenant_id,actor_id,record_id,mode,elapsed_ms) VALUES(?,?,?,?,?) ON DUPLICATE KEY UPDATE id=id",actor.tenantId(),actor.userId(),body.recordId(),body.mode(),body.elapsedMs());
   return true;
  }));
 }
}
