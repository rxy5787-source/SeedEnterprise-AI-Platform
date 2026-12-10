package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;
import org.springframework.security.access.AccessDeniedException;
import java.util.Set;
@RestController
@RequestMapping("/seed/skill-executions")
public class SeedSkillUsageController {
 private final SeedAccess access;
 private final JdbcTemplate jdbc;
 public SeedSkillUsageController(SeedAccess access,JdbcTemplate jdbc){this.access=access;this.jdbc=jdbc;}
 public record Usage(String decision,int appliedFields,int modifiedFields){}
 @PostMapping("/{id}/usage")
 public CommonResult<Boolean> usage(@PathVariable("id") long id,@RequestBody Usage body){
  return CommonResult.success(SeedErrors.invoke(()->{
   var actor=access.current();
   if(body==null||body.decision()==null||!Set.of("CONFIRMED","DISCARDED").contains(body.decision())||body.appliedFields()<0||body.appliedFields()>200||body.modifiedFields()<0||body.modifiedFields()>body.appliedFields()||("DISCARDED".equals(body.decision())&&(body.appliedFields()!=0||body.modifiedFields()!=0))||("CONFIRMED".equals(body.decision())&&body.appliedFields()==0))throw new IllegalArgumentException("INVALID_INPUT");
   var rows=jdbc.queryForList("SELECT id FROM seed_skill_execution WHERE id=? AND tenant_id=? AND actor_id=? AND status='SUCCEEDED'",id,actor.tenantId(),actor.userId());
   if(rows.size()!=1)throw new AccessDeniedException("Execution unavailable");
   jdbc.update("INSERT INTO seed_skill_usage(execution_id,tenant_id,actor_id,decision,applied_fields,modified_fields) VALUES(?,?,?,?,?,?) ON DUPLICATE KEY UPDATE execution_id=execution_id",id,actor.tenantId(),actor.userId(),body.decision(),body.appliedFields(),body.modifiedFields());
   var saved=jdbc.queryForMap("SELECT decision,applied_fields,modified_fields FROM seed_skill_usage WHERE execution_id=? AND tenant_id=? AND actor_id=?",id,actor.tenantId(),actor.userId());
   if(!body.decision().equals(saved.get("decision"))||((Number)saved.get("applied_fields")).intValue()!=body.appliedFields()||((Number)saved.get("modified_fields")).intValue()!=body.modifiedFields())throw new IllegalArgumentException("INVALID_INPUT");
   return true;
  }));
 }
}
