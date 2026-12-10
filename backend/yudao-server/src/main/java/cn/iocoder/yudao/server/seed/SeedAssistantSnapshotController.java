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
 public CommonResult<List<Map<String,Object>>> list(){
  var a=access.current();
  var rows=jdbc.queryForList("SELECT CAST(d.execution_id AS CHAR) AS id,d.skill,CAST(d.business_id AS CHAR) AS business_id,CAST(d.task_id AS CHAR) AS task_id,d.created_at"+BASE+" ORDER BY d.execution_id DESC LIMIT 50",a.tenantId(),a.userId(),a.deptId());
  return CommonResult.success(rows.stream().filter(row->allowed(a,row)).toList());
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
