package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;
import java.util.*;

@RestController
@RequestMapping("/seed/department-routes")
public class SeedDepartmentRouteController {
 private final JdbcTemplate jdbc;
 private final SeedAccess access;
 private static final Map<String,Set<String>> EDGES=Map.of(
 "plan:submit",Set.of("plan:review"),"plan:review",Set.of("harvest:complete"),
 "harvest:complete",Set.of("processing:complete"),"processing:complete",Set.of("report:submit"),
 "report:submit",Set.of("report:review"),"report:review",Set.of("receipt:confirm","exception:handle","report:submit"),
 "exception:handle",Set.of("exception:decide"),"exception:decide",Set.of("report:submit"));
 private static final Map<String,String> TARGET_ROLES=Map.of("plan:review","seed_production_reviewer","harvest:complete","seed_production_operator","processing:complete","seed_processing_operator","report:submit","seed_quality_operator","report:review","seed_quality_reviewer","receipt:confirm","seed_warehouse_operator","exception:handle","seed_quality_operator","exception:decide","seed_quality_reviewer");
 private boolean eligible(long tenant,long dept,String action){
  String role="plan:submit".equals(action)?"seed_production_operator":TARGET_ROLES.get(action);
  if(role==null)return false;
  if(jdbc.queryForObject("SELECT COUNT(*) FROM system_dept WHERE tenant_id=? AND id=? AND deleted=0 AND status=0",Integer.class,tenant,dept)!=1)return false;
  return jdbc.queryForList("SELECT id FROM system_users WHERE tenant_id=? AND dept_id=? AND status=0 AND deleted=0",Long.class,tenant,dept).stream().anyMatch(id->access.eligible(id,tenant,dept,role,action));
 }
 @GetMapping("/eligible-departments")
 public CommonResult<List<Map<String,Object>>> eligibleDepartments(@RequestParam String targetAction){
  var a=access.require("task:assign");
  if(!TARGET_ROLES.containsKey(targetAction))throw new IllegalArgumentException("INVALID_INPUT");
  return CommonResult.success(jdbc.queryForList("SELECT CAST(id AS CHAR) id,name FROM system_dept WHERE tenant_id=? AND deleted=0 AND status=0 ORDER BY id LIMIT 500",a.tenantId()).stream().filter(d->eligible(a.tenantId(),Long.parseLong(d.get("id").toString()),targetAction)).toList());
 }
 public SeedDepartmentRouteController(JdbcTemplate jdbc,SeedAccess access){this.jdbc=jdbc;this.access=access;}
 public record Rule(String initiatingAction,String targetAction,long targetDeptId,boolean enabled){}
 public record Suggestion(String source,String target,String departmentId,String departmentName,String status){}
 private List<Suggestion> suggestions(SeedAccess.Actor a){
  var depts=jdbc.queryForList("SELECT CAST(id AS CHAR) id,name FROM system_dept WHERE tenant_id=? AND deleted=0 AND status=0 ORDER BY id",a.tenantId());
  List<Suggestion> result=new ArrayList<>();
  for(var edge:new TreeMap<>(EDGES).entrySet()){
   String s=edge.getKey();
   if(!eligible(a.tenantId(),a.deptId(),s))continue;
   for(String t:new TreeSet<>(edge.getValue())){
    if(jdbc.queryForObject("SELECT COUNT(*) FROM seed_department_route WHERE tenant_id=? AND source_dept_id=? AND initiating_action=? AND target_action=?",Integer.class,a.tenantId(),a.deptId(),s,t)>0){result.add(new Suggestion(s,t,null,null,"EXISTING"));continue;}
    var candidates=depts.stream().filter(d->eligible(a.tenantId(),Long.parseLong(d.get("id").toString()),t)).toList();
    if(candidates.size()!=1){result.add(new Suggestion(s,t,null,null,candidates.isEmpty()?"NO_CANDIDATE":"AMBIGUOUS"));continue;}
    var d=candidates.get(0);result.add(new Suggestion(s,t,d.get("id").toString(),d.get("name").toString(),"READY"));
   }
  }
  return result;
 }
 @GetMapping("/suggestions")
 public CommonResult<List<Suggestion>> preview(){return CommonResult.success(suggestions(access.require("task:assign")));}
 @PostMapping("/initialize")
 @org.springframework.transaction.annotation.Transactional(rollbackFor=Exception.class)
 public CommonResult<Integer> initialize(@RequestBody List<Rule> approved){
  var a=access.require("task:assign");
  if(approved==null||approved.size()>10)throw new IllegalArgumentException("INVALID_INPUT");
  var ready=suggestions(a);
  int count=0;
  for(var rule:approved){
   if(rule==null||!rule.enabled()||ready.stream().noneMatch(s->"READY".equals(s.status())&&s.source().equals(rule.initiatingAction())&&s.target().equals(rule.targetAction())&&s.departmentId().equals(Long.toString(rule.targetDeptId()))))continue;
   count+=jdbc.update("INSERT INTO seed_department_route(tenant_id,source_dept_id,initiating_action,target_action,target_dept_id,enabled) SELECT ?,?,?,?,?,1 WHERE NOT EXISTS (SELECT 1 FROM seed_department_route WHERE tenant_id=? AND source_dept_id=? AND initiating_action=? AND target_action=?) ON DUPLICATE KEY UPDATE enabled=enabled",a.tenantId(),a.deptId(),rule.initiatingAction(),rule.targetAction(),rule.targetDeptId(),a.tenantId(),a.deptId(),rule.initiatingAction(),rule.targetAction());
  }
  return CommonResult.success(count);
 }
 @GetMapping
 public CommonResult<List<Map<String,Object>>> list(){
  var a=access.require("task:assign");
  return CommonResult.success(jdbc.queryForList("SELECT initiating_action,target_action,CAST(target_dept_id AS CHAR) target_dept_id,enabled FROM seed_department_route WHERE tenant_id=? AND source_dept_id=? ORDER BY initiating_action,target_action,target_dept_id LIMIT 500",a.tenantId(),a.deptId()));
 }
 @GetMapping("/departments")
 public CommonResult<List<Map<String,Object>>> departments(){
  var a=access.require("task:assign");
  return CommonResult.success(jdbc.queryForList("SELECT CAST(id AS CHAR) id,name FROM system_dept WHERE tenant_id=? AND deleted=0 AND status=0 ORDER BY id LIMIT 500",a.tenantId()));
 }
 @PostMapping
 @org.springframework.transaction.annotation.Transactional(rollbackFor=Exception.class)
 public CommonResult<Boolean> save(@RequestBody Rule b){
  return SeedErrors.invoke(()->{
   var a=access.require("task:assign");
   if(b==null||b.initiatingAction()==null||b.targetAction()==null||!EDGES.getOrDefault(b.initiatingAction(),Set.of()).contains(b.targetAction())||b.targetDeptId()<=0)throw new IllegalArgumentException("INVALID_INPUT");
   if(b.enabled() && (!eligible(a.tenantId(),a.deptId(),b.initiatingAction()) || !eligible(a.tenantId(),b.targetDeptId(),b.targetAction())))throw new IllegalArgumentException("INVALID_INPUT");
   if(!b.enabled() && jdbc.queryForObject("SELECT COUNT(*) FROM seed_department_route WHERE tenant_id=? AND source_dept_id=? AND initiating_action=? AND target_action=? AND target_dept_id=?",Integer.class,a.tenantId(),a.deptId(),b.initiatingAction(),b.targetAction(),b.targetDeptId())!=1)throw new IllegalArgumentException("INVALID_INPUT");
   jdbc.update("INSERT INTO seed_department_route(tenant_id,source_dept_id,initiating_action,target_action,target_dept_id,enabled) VALUES(?,?,?,?,?,?) ON DUPLICATE KEY UPDATE enabled=VALUES(enabled)",a.tenantId(),a.deptId(),b.initiatingAction(),b.targetAction(),b.targetDeptId(),b.enabled()?1:0);
   return CommonResult.success(true);
  });
 }
 @GetMapping("/destinations")
 public CommonResult<List<Map<String,Object>>> destinations(@RequestParam String initiatingAction,@RequestParam String targetAction){
  return SeedErrors.invoke(()->{
  var a=access.require(initiatingAction);
  if(!EDGES.getOrDefault(initiatingAction,Set.of()).contains(targetAction))throw new IllegalArgumentException("INVALID_INPUT");
  return CommonResult.success(jdbc.queryForList("SELECT CAST(d.id AS CHAR) id,d.name FROM seed_department_route r JOIN system_dept d ON d.tenant_id=r.tenant_id AND d.id=r.target_dept_id WHERE r.tenant_id=? AND r.source_dept_id=? AND r.initiating_action=? AND r.target_action=? AND r.enabled=1 AND d.deleted=0 AND d.status=0 ORDER BY d.id LIMIT 500",a.tenantId(),a.deptId(),initiatingAction,targetAction).stream().filter(d->eligible(a.tenantId(),Long.parseLong(d.get("id").toString()),targetAction)).toList());
  });
 }
}
