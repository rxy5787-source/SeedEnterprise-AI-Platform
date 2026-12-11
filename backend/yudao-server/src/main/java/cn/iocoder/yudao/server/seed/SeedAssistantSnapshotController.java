package cn.iocoder.yudao.server.seed;

import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import cn.iocoder.yudao.framework.common.exception.ServiceException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.*;

@RestController
@RequestMapping("/seed/assistant/snapshots")
public class SeedAssistantSnapshotController {
 private final JdbcTemplate jdbc;
 private final SeedAccess access;
 private final ObjectMapper json;
 private static final Map<String,String> ACTION=Map.of("production","plan:write","processing","processing:complete","field_records","harvest:complete","inspection","report:submit","receipt","receipt:confirm");
 private static final Map<String,String> TYPE=Map.of("processing","production_batch","field_records","plan","inspection","processing_batch","receipt","release");
 public SeedAssistantSnapshotController(JdbcTemplate jdbc,SeedAccess access,ObjectMapper json){this.jdbc=jdbc;this.access=access;this.json=json;}
 private boolean allowed(SeedAccess.Actor a,Map<String,Object> row){
  String skill=(String)row.get("skill"),action=ACTION.get(skill);
  if(action==null||!access.allows(a,action))return false;
  if("production".equals(skill))return row.get("task_id")==null&&row.get("business_id")==null;
  var roles=jdbc.queryForList("SELECT candidate_role FROM seed_task WHERE tenant_id=? AND id=? AND biz_type=? AND biz_id=? AND action=? AND status='CLAIMED' AND assignee_id=? AND candidate_dept_id=?",a.tenantId(),row.get("task_id"),TYPE.get(skill),row.get("business_id"),action,a.userId(),a.deptId());
  return roles.size()==1&&a.roles().contains(roles.get(0).get("candidate_role"));
 }
 private static final String BASE=" FROM seed_assistant_draft_snapshot d JOIN seed_assistant_execution e ON e.id=d.execution_id WHERE e.tenant_id=? AND e.actor_id=? AND e.dept_id=? AND e.status='SUCCEEDED' AND e.operation='draft'";
 @GetMapping
 public CommonResult<List<Map<String,Object>>> list(@RequestParam(value="sessionId",required=false) Long sessionId){
  var a=access.current();
  if(sessionId!=null&&jdbc.queryForList("SELECT id FROM seed_assistant_session WHERE id=? AND tenant_id=? AND actor_id=? AND dept_id=?",sessionId,a.tenantId(),a.userId(),a.deptId()).size()!=1)throw new ServiceException(404,"会话不可用");
  String select="SELECT CAST(d.execution_id AS CHAR) AS id,d.skill,CAST(d.business_id AS CHAR) AS business_id,CAST(d.task_id AS CHAR) AS task_id,CAST(d.session_id AS CHAR) AS session_id,d.created_at"+BASE;
  var rows=sessionId==null?jdbc.queryForList(select+" ORDER BY d.execution_id DESC LIMIT 50",a.tenantId(),a.userId(),a.deptId()):jdbc.queryForList(select+" AND d.session_id=? AND EXISTS (SELECT 1 FROM seed_assistant_session s WHERE s.id=d.session_id AND s.tenant_id=e.tenant_id AND s.actor_id=e.actor_id AND s.dept_id=e.dept_id) ORDER BY d.execution_id DESC LIMIT 50",a.tenantId(),a.userId(),a.deptId(),sessionId);
  return CommonResult.success(rows.stream().filter(row->allowed(a,row)).toList());
 }
 public record FieldReview(String field,String verdict){}
 @PostMapping("/{id}/field-feedback")
 @org.springframework.transaction.annotation.Transactional
 public CommonResult<Boolean> feedback(@PathVariable("id") long id,@RequestBody FieldReview body){
  if(body==null||body.field()==null||body.field().length()>128||body.verdict()==null||!Set.of("CORRECT","INCORRECT","UNSURE").contains(body.verdict()))throw new ServiceException(400,"评价参数无效");
  var a=access.current();
  var rows=jdbc.queryForList("SELECT d.skill,d.business_id,d.task_id,d.fields_json"+BASE+" AND d.execution_id=? FOR UPDATE",a.tenantId(),a.userId(),a.deptId(),id);
  if(rows.size()!=1||!allowed(a,rows.get(0)))throw new ServiceException(404,"草稿不可用");
  try{if(!json.readTree(String.valueOf(rows.get(0).get("fields_json"))).has(body.field()))throw new ServiceException(400,"字段不存在");}
  catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new ServiceException(500,"草稿无法读取");}
  jdbc.update("INSERT INTO seed_assistant_field_feedback(execution_id,field_name,verdict) VALUES(?,?,?) ON DUPLICATE KEY UPDATE verdict=verdict",id,body.field(),body.verdict());
  String stored=jdbc.queryForObject("SELECT verdict FROM seed_assistant_field_feedback WHERE execution_id=? AND field_name=?",String.class,id,body.field());
  if(!body.verdict().equals(stored))throw new ServiceException(409,"该字段已评价");
  return CommonResult.success(true);
 }
 @GetMapping("/field-metrics")
 public CommonResult<List<Map<String,Object>>> fieldMetrics(){
  var a=access.current();
  return CommonResult.success(jdbc.queryForList("SELECT d.skill,f.field_name,f.verdict,COUNT(*) AS sample_count FROM seed_assistant_field_feedback f JOIN seed_assistant_draft_snapshot d ON d.execution_id=f.execution_id JOIN seed_assistant_execution e ON e.id=d.execution_id WHERE e.tenant_id=? AND e.actor_id=? AND e.dept_id=? AND f.created_at>=CURRENT_TIMESTAMP(3)-INTERVAL 7 DAY GROUP BY d.skill,f.field_name,f.verdict ORDER BY d.skill,f.field_name,f.verdict",a.tenantId(),a.userId(),a.deptId()));
 }
 @GetMapping("/{id}")
 public CommonResult<Map<String,Object>> read(@PathVariable("id") long id){
  var a=access.current();
  var rows=jdbc.queryForList("SELECT CAST(d.execution_id AS CHAR) AS id,d.skill,CAST(d.business_id AS CHAR) AS business_id,CAST(d.task_id AS CHAR) AS task_id,d.created_at,d.fields_json"+BASE+" AND d.execution_id=?",a.tenantId(),a.userId(),a.deptId(),id);
  if(rows.size()!=1||!allowed(a,rows.get(0)))throw new ServiceException(404,"历史草稿不可用");
  var row=new LinkedHashMap<>(rows.get(0));
  try{row.put("fields",json.readTree(String.valueOf(row.remove("fields_json"))));}
  catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new ServiceException(500,"历史草稿无法读取");}
  return CommonResult.success(row);
 }
}
