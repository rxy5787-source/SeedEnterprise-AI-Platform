package cn.iocoder.yudao.server.seed;

import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import cn.iocoder.yudao.framework.common.exception.ServiceException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.web.bind.annotation.*;
import java.util.*;

@RestController
@RequestMapping("/seed/assistant/sessions")
public class SeedAssistantSessionController {
 private final JdbcTemplate jdbc;
 private final SeedAccess access;
 public SeedAssistantSessionController(JdbcTemplate jdbc,SeedAccess access){this.jdbc=jdbc;this.access=access;}
 public record Save(String text,Integer version){}
 private String validate(Save body){
  if(body==null||body.text()==null||body.text().isBlank()||body.text().length()>8000)throw new ServiceException(400,"请输入有效工作内容");
  return body.text();
 }
 @PostMapping
 public CommonResult<Map<String,Object>> create(@RequestBody Save body){
  var actor=access.current();String input=validate(body);
  var key=new GeneratedKeyHolder();
  jdbc.update(c->{var p=c.prepareStatement("INSERT INTO seed_assistant_session(tenant_id,actor_id,dept_id,input_text) VALUES(?,?,?,?)",java.sql.Statement.RETURN_GENERATED_KEYS);p.setLong(1,actor.tenantId());p.setLong(2,actor.userId());p.setLong(3,actor.deptId());p.setString(4,input);return p;},key);
  return CommonResult.success(Map.of("id",Objects.requireNonNull(key.getKey()).toString(),"version",0));
 }
 @GetMapping
 public CommonResult<List<Map<String,Object>>> list(){
  var a=access.current();
  return CommonResult.success(jdbc.queryForList("SELECT CAST(id AS CHAR) id,version,created_at,updated_at FROM seed_assistant_session WHERE tenant_id=? AND actor_id=? AND dept_id=? ORDER BY updated_at DESC,id DESC LIMIT 50",a.tenantId(),a.userId(),a.deptId()));
 }
 @GetMapping("/{id}")
 public CommonResult<Map<String,Object>> read(@PathVariable("id") long id){
  var a=access.current();
  var rows=jdbc.queryForList("SELECT CAST(id AS CHAR) id,input_text,version FROM seed_assistant_session WHERE id=? AND tenant_id=? AND actor_id=? AND dept_id=?",id,a.tenantId(),a.userId(),a.deptId());
  if(rows.size()!=1)throw new ServiceException(404,"会话不可用");
  return CommonResult.success(rows.get(0));
 }
 @org.springframework.transaction.annotation.Transactional
 @PutMapping("/{id}")
 public CommonResult<Map<String,Object>> update(@PathVariable("id") long id,@RequestBody Save body){
  var a=access.current();String input=validate(body);
  if(body.version()==null||body.version()<0||body.version()==Integer.MAX_VALUE)throw new ServiceException(400,"版本无效");
  var previous=jdbc.queryForList("SELECT input_text FROM seed_assistant_session WHERE id=? AND tenant_id=? AND actor_id=? AND dept_id=? AND version=? FOR UPDATE",id,a.tenantId(),a.userId(),a.deptId(),body.version());
  if(previous.size()!=1)throw new ServiceException(409,"会话不可用或版本已变化");
  jdbc.update("INSERT INTO seed_assistant_context_revision(session_id,version,input_text) VALUES(?,?,?)",id,body.version(),previous.get(0).get("input_text"));
  jdbc.update("DELETE FROM seed_assistant_context_revision WHERE session_id=? AND version<?",id,Math.max(0,body.version()-19));
  int n=jdbc.update("UPDATE seed_assistant_session SET input_text=?,version=version+1 WHERE id=? AND tenant_id=? AND actor_id=? AND dept_id=? AND version=?",input,id,a.tenantId(),a.userId(),a.deptId(),body.version());
  if(n!=1)throw new ServiceException(409,"会话不可用或版本已变化，请重新打开");
  return CommonResult.success(Map.of("id",Long.toString(id),"version",body.version()+1));
 }
 @GetMapping("/{id}/revisions")
 public CommonResult<List<Map<String,Object>>> revisions(@PathVariable("id") long id){
  var a=access.current();
  return CommonResult.success(jdbc.queryForList("SELECT r.version,r.created_at FROM seed_assistant_context_revision r JOIN seed_assistant_session s ON s.id=r.session_id WHERE s.id=? AND s.tenant_id=? AND s.actor_id=? AND s.dept_id=? ORDER BY r.version DESC LIMIT 20",id,a.tenantId(),a.userId(),a.deptId()));
 }
 @GetMapping("/{id}/revisions/{version}")
 public CommonResult<Map<String,Object>> revision(@PathVariable("id") long id,@PathVariable("version") int version){
  var a=access.current();
  var rows=jdbc.queryForList("SELECT r.version,r.input_text FROM seed_assistant_context_revision r JOIN seed_assistant_session s ON s.id=r.session_id WHERE s.id=? AND s.tenant_id=? AND s.actor_id=? AND s.dept_id=? AND r.version=?",id,a.tenantId(),a.userId(),a.deptId(),version);
  if(rows.size()!=1)throw new ServiceException(404,"历史版本不可用");
  return CommonResult.success(rows.get(0));
 }
 @DeleteMapping("/{id}")
 public CommonResult<Boolean> delete(@PathVariable("id") long id,@RequestParam("version") int version){
  var a=access.current();
  int n=jdbc.update("DELETE FROM seed_assistant_session WHERE id=? AND tenant_id=? AND actor_id=? AND dept_id=? AND version=?",id,a.tenantId(),a.userId(),a.deptId(),version);
  if(n!=1)throw new ServiceException(409,"会话不可用或版本已变化");
  return CommonResult.success(true);
 }
}
