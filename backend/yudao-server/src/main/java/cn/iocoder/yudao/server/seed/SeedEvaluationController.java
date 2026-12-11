package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import cn.iocoder.yudao.module.system.service.permission.PermissionService;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;
import org.springframework.security.access.AccessDeniedException;
import java.util.*;
@RestController
@RequestMapping("/seed/evaluation")
public class SeedEvaluationController {
 private final SeedAccess access;
 private final PermissionService permissions;
 private final JdbcTemplate jdbc;
 public SeedEvaluationController(SeedAccess access,PermissionService permissions,JdbcTemplate jdbc){this.access=access;this.permissions=permissions;this.jdbc=jdbc;}
 @GetMapping
 public CommonResult<Map<String,Object>> summary(){
  var actor=access.current();
  if(permissions.getEnableUserRoleListByUserIdFromCache(actor.userId()).stream().noneMatch(r->Set.of("super_admin","seed_technical_admin","seed_ai_product_manager","seed_department_lead").contains(r.getCode())))throw new AccessDeniedException("Evaluation access denied");
  var totals=jdbc.queryForMap("""
   SELECT COUNT(*) AS attempts,
   COUNT(CASE WHEN e.status='SUCCEEDED' THEN 1 END) AS succeeded,
   COUNT(CASE WHEN e.status IN ('FAILED','INVALID_OUTPUT') THEN 1 END) AS failed,
   COUNT(CASE WHEN e.status='STALE' THEN 1 END) AS stale,
   COUNT(CASE WHEN e.status='RUNNING' THEN 1 END) AS running,
   AVG(CASE WHEN e.status<>'RUNNING' THEN e.elapsed_ms END) AS avg_ms,
   COUNT(CASE WHEN e.status='SUCCEEDED' AND JSON_LENGTH(e.evidence_json)>0 THEN 1 END) AS retrieved,
   COUNT(CASE WHEN e.status='SUCCEEDED' AND JSON_SEARCH(e.output_json,'one','%',NULL,'$.findings[*].evidenceIds[*]') IS NOT NULL THEN 1 END) AS cited,
   COUNT(CASE WHEN e.status='SUCCEEDED' AND f.id IS NOT NULL THEN 1 END) AS rated,
   COUNT(CASE WHEN e.status='SUCCEEDED' AND f.rating='HELPFUL' THEN 1 END) AS helpful,
   COUNT(CASE WHEN e.status='SUCCEEDED' AND f.rating='INCORRECT' THEN 1 END) AS incorrect
   FROM seed_ai_execution e LEFT JOIN seed_ai_feedback f ON f.tenant_id=e.tenant_id AND f.execution_id=e.id AND f.actor_id=e.actor_id
    AND f.id=(SELECT MAX(f2.id) FROM seed_ai_feedback f2 WHERE f2.tenant_id=e.tenant_id AND f2.execution_id=e.id AND f2.actor_id=e.actor_id)
   WHERE e.tenant_id=? AND e.actor_id=?
   """,actor.tenantId(),actor.userId());
  return CommonResult.success(Map.of("scope","本人已记录的质检AI执行","totals",totals));
 }
 @GetMapping("/skills")
 public CommonResult<Map<String,Object>> skills(){
  var actor=access.current();
  if(permissions.getEnableUserRoleListByUserIdFromCache(actor.userId()).stream().noneMatch(r->Set.of("super_admin","seed_technical_admin","seed_ai_product_manager","seed_department_lead").contains(r.getCode())))throw new AccessDeniedException("Evaluation access denied");
  var rows=jdbc.queryForList("""
   SELECT skill,COUNT(*) AS attempts,
   COUNT(CASE WHEN e.status='SUCCEEDED' THEN 1 END) AS succeeded,
   COUNT(CASE WHEN e.status='FAILED' THEN 1 END) AS failed,
   COUNT(CASE WHEN e.status='RUNNING' THEN 1 END) AS running,
   AVG(e.elapsed_ms) AS avg_ms,
   COUNT(CASE WHEN e.status='SUCCEEDED' AND u.decision='CONFIRMED' THEN 1 END) AS confirmed,
   COUNT(CASE WHEN e.status='SUCCEEDED' AND u.decision='DISCARDED' THEN 1 END) AS discarded,
   COUNT(CASE WHEN e.status='SUCCEEDED' AND u.execution_id IS NULL THEN 1 END) AS unknown_usage,
   COALESCE(SUM(CASE WHEN e.status='SUCCEEDED' AND u.decision='CONFIRMED' THEN u.applied_fields ELSE 0 END),0) AS applied_fields,
   COALESCE(SUM(CASE WHEN e.status='SUCCEEDED' AND u.decision='CONFIRMED' THEN u.modified_fields ELSE 0 END),0) AS modified_fields
   FROM seed_skill_execution e LEFT JOIN seed_skill_usage u ON u.execution_id=e.id AND u.tenant_id=e.tenant_id AND u.actor_id=e.actor_id
   WHERE e.tenant_id=? AND e.actor_id=? GROUP BY e.skill ORDER BY e.skill
   """,actor.tenantId(),actor.userId());
  return CommonResult.success(Map.of("scope","本人已记录的智能填表执行","rows",rows));
 }
 @GetMapping("/timing")
 public CommonResult<Map<String,Object>> timing(){
  var actor=access.current();
  if(permissions.getEnableUserRoleListByUserIdFromCache(actor.userId()).stream().noneMatch(r->Set.of("super_admin","seed_technical_admin","seed_ai_product_manager","seed_department_lead").contains(r.getCode())))throw new AccessDeniedException("Evaluation access denied");
  var rows=jdbc.queryForList("SELECT mode,COUNT(*) AS samples,AVG(elapsed_ms) AS avg_ms,MIN(elapsed_ms) AS min_ms,MAX(elapsed_ms) AS max_ms FROM seed_operation_timing WHERE tenant_id=? AND actor_id=? GROUP BY mode",actor.tenantId(),actor.userId());
  var receipts=jdbc.queryForList("SELECT mode,COUNT(*) AS samples,AVG(elapsed_ms) AS avg_ms,MIN(elapsed_ms) AS min_ms,MAX(elapsed_ms) AS max_ms FROM seed_receipt_timing WHERE tenant_id=? AND actor_id=? GROUP BY mode",actor.tenantId(),actor.userId());
  rows.forEach(row->row.put("scene","processing"));
  receipts.forEach(row->row.put("scene","receipt"));
  var combined=new ArrayList<Map<String,Object>>(rows);combined.addAll(receipts);
  var plans=jdbc.queryForList("SELECT mode,COUNT(*) AS samples,AVG(elapsed_ms) AS avg_ms,MIN(elapsed_ms) AS min_ms,MAX(elapsed_ms) AS max_ms FROM seed_plan_timing WHERE tenant_id=? AND actor_id=? GROUP BY mode",actor.tenantId(),actor.userId());
  plans.forEach(row->row.put("scene","production"));combined.addAll(plans);
  for(String scene:List.of("harvest","inspection")){
   var samples=jdbc.queryForList("SELECT mode,COUNT(*) AS samples,AVG(elapsed_ms) AS avg_ms,MIN(elapsed_ms) AS min_ms,MAX(elapsed_ms) AS max_ms FROM seed_"+scene+"_timing WHERE tenant_id=? AND actor_id=? GROUP BY mode",actor.tenantId(),actor.userId());
   samples.forEach(row->row.put("scene",scene));combined.addAll(samples);
  }
  return CommonResult.success(Map.of("scope","本人五类业务成功样本","rows",combined));
 }
}
