package cn.iocoder.yudao.server.seed;

import org.springframework.stereotype.Component;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.support.TransactionTemplate;
import java.util.function.Supplier;
import java.util.Map;
import java.util.List;

@Component
public class SeedAssistantRuntime {
 private final JdbcTemplate jdbc;
 private final TransactionTemplate tx;
 private final SeedAccess access;
 public SeedAssistantRuntime(JdbcTemplate jdbc,TransactionTemplate tx,SeedAccess access){
  this.jdbc=jdbc;this.tx=tx;this.access=access;
 }
 public <T> T execute(String operation,Supplier<T> work){
  return execute(operation,null,null,null,null,work);
 }
 public <T> T execute(String operation,String skill,Long businessId,Long taskId,Long sessionId,Supplier<T> work){
  var actor=access.current();
  if(sessionId!=null&&jdbc.queryForObject("SELECT COUNT(*) FROM seed_assistant_session WHERE id=? AND tenant_id=? AND actor_id=? AND dept_id=?",Long.class,sessionId,actor.tenantId(),actor.userId(),actor.deptId())!=1L)throw new org.springframework.security.access.AccessDeniedException("Session unavailable");
  long window=System.currentTimeMillis()/3600000L;
  Long id=tx.execute(status->{
   jdbc.update("INSERT INTO seed_assistant_budget(tenant_id,actor_id,window_start,calls) VALUES(?,?,?,0) ON DUPLICATE KEY UPDATE calls=calls",actor.tenantId(),actor.userId(),window);
   int changed=jdbc.update("UPDATE seed_assistant_budget SET calls=calls+1 WHERE tenant_id=? AND actor_id=? AND window_start=? AND calls<60",actor.tenantId(),actor.userId(),window);
   if(changed!=1)throw new cn.iocoder.yudao.framework.common.exception.ServiceException(429,"助手每小时调用额度已用完");
   jdbc.update("INSERT INTO seed_assistant_execution(tenant_id,actor_id,dept_id,operation,status) VALUES(?,?,?,?,'RUNNING')",actor.tenantId(),actor.userId(),actor.deptId(),operation);
   return jdbc.queryForObject("SELECT LAST_INSERT_ID()",Long.class);
  });
  long start=System.nanoTime();
  String outcome="FAILED";
  try{
   T result=work.get();
   if(result instanceof cn.iocoder.yudao.framework.common.pojo.CommonResult<?> response&&!response.isSuccess())return result;
   if("plan".equals(operation)&&result instanceof cn.iocoder.yudao.framework.common.pojo.CommonResult<?> response&&response.getData() instanceof Map<?,?> data){
    String predicted=data.get("skill") instanceof String routed?routed:"CLARIFY";
    jdbc.update("UPDATE seed_assistant_execution SET routed_skill=? WHERE id=? AND tenant_id=? AND actor_id=?",predicted,id,actor.tenantId(),actor.userId());
    @SuppressWarnings("unchecked") Map<String,Object> mutable=new java.util.LinkedHashMap<>((Map<String,Object>)data);
    mutable.put("routeExecutionId",Long.toString(id));
    @SuppressWarnings("unchecked") T wrapped=(T)cn.iocoder.yudao.framework.common.pojo.CommonResult.success(mutable);
    result=wrapped;
   }
   if("knowledge".equals(operation)&&result instanceof cn.iocoder.yudao.framework.common.pojo.CommonResult<?> response&&response.getData() instanceof Map<?,?> data){
    int count=data.get("citationIds") instanceof List<?> ids?ids.size():0;
    jdbc.update("UPDATE seed_assistant_execution SET citation_count=? WHERE id=? AND tenant_id=? AND actor_id=?",count,id,actor.tenantId(),actor.userId());
    @SuppressWarnings("unchecked") Map<String,Object> mutable=new java.util.LinkedHashMap<>((Map<String,Object>)data);
    mutable.put("knowledgeExecutionId",Long.toString(id));
    @SuppressWarnings("unchecked") T wrapped=(T)cn.iocoder.yudao.framework.common.pojo.CommonResult.success(mutable);
    result=wrapped;
   }
   if("draft".equals(operation)&&skill!=null&&result instanceof cn.iocoder.yudao.framework.common.pojo.CommonResult<?> response&&response.getData() instanceof Map<?,?> data&&data.get("fields") instanceof Map<?,?> fields){
    String snapshot;
    try{snapshot=new com.fasterxml.jackson.databind.ObjectMapper().writeValueAsString(fields);}
    catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new IllegalArgumentException("INVALID_INPUT",e);}
    if(snapshot.getBytes(java.nio.charset.StandardCharsets.UTF_8).length>65536)throw new IllegalArgumentException("INVALID_INPUT");
    var current=access.current();
    if(current.tenantId()!=actor.tenantId()||current.userId()!=actor.userId()||current.deptId()!=actor.deptId())throw new org.springframework.security.access.AccessDeniedException("Identity changed");
    tx.executeWithoutResult(status->{
     if(sessionId!=null&&jdbc.queryForList("SELECT id FROM seed_assistant_session WHERE id=? AND tenant_id=? AND actor_id=? AND dept_id=? FOR UPDATE",sessionId,actor.tenantId(),actor.userId(),actor.deptId()).size()!=1)throw new org.springframework.security.access.AccessDeniedException("Session unavailable");
     jdbc.update("INSERT INTO seed_assistant_draft_snapshot(execution_id,skill,business_id,task_id,fields_json,session_id) VALUES(?,?,?,?,?,?)",id,skill,businessId,taskId,snapshot,sessionId);
    });
    @SuppressWarnings("unchecked") Map<String,Object> mutable=new java.util.LinkedHashMap<>((Map<String,Object>)data);
    mutable.put("draftExecutionId",Long.toString(id));
    @SuppressWarnings("unchecked") T wrapped=(T)cn.iocoder.yudao.framework.common.pojo.CommonResult.success(mutable);
    result=wrapped;
   }
   outcome="SUCCEEDED";
   return result;
  }finally{
   jdbc.update("UPDATE seed_assistant_execution SET status=?,finished_at=CURRENT_TIMESTAMP(3),duration_ms=? WHERE id=? AND tenant_id=? AND actor_id=? AND status='RUNNING'",outcome,(System.nanoTime()-start)/1000000L,id,actor.tenantId(),actor.userId());
  }
 }
 public void routeFeedback(long id,String selected){
  var a=access.current();
  int n=jdbc.update("""
   INSERT INTO seed_assistant_route_feedback(execution_id,predicted_skill,selected_skill)
   SELECT id,routed_skill,? FROM seed_assistant_execution
   WHERE id=? AND tenant_id=? AND actor_id=? AND dept_id=? AND operation='plan' AND status='SUCCEEDED' AND routed_skill IS NOT NULL
   ON DUPLICATE KEY UPDATE execution_id=execution_id
   """,selected,id,a.tenantId(),a.userId(),a.deptId());
  var rows=jdbc.queryForList("SELECT f.selected_skill FROM seed_assistant_route_feedback f JOIN seed_assistant_execution e ON e.id=f.execution_id WHERE e.id=? AND e.tenant_id=? AND e.actor_id=? AND e.dept_id=?",id,a.tenantId(),a.userId(),a.deptId());
  if(rows.size()!=1||!selected.equals(rows.get(0).get("selected_skill")))throw new cn.iocoder.yudao.framework.common.exception.ServiceException(409,"反馈不可用或已记录其他选择");
 }
 public void knowledgeFeedback(long id,String verdict,String citation){
  var a=access.current();
  if(!java.util.Set.of("HELPFUL","UNHELPFUL","INCORRECT").contains(verdict)||!java.util.Set.of("SUPPORTED","UNSUPPORTED","NOT_CHECKED").contains(citation))throw new IllegalArgumentException("INVALID_INPUT");
  jdbc.update("""
   INSERT INTO seed_assistant_knowledge_feedback(execution_id,verdict,citation_verdict)
   SELECT id,?,? FROM seed_assistant_execution
   WHERE id=? AND tenant_id=? AND actor_id=? AND dept_id=? AND operation='knowledge' AND status='SUCCEEDED'
   AND citation_count IS NOT NULL AND (citation_count>0 OR ?='NOT_CHECKED')
   ON DUPLICATE KEY UPDATE execution_id=execution_id
   """,verdict,citation,id,a.tenantId(),a.userId(),a.deptId(),citation);
  var rows=jdbc.queryForList("SELECT f.verdict,f.citation_verdict FROM seed_assistant_knowledge_feedback f JOIN seed_assistant_execution e ON e.id=f.execution_id WHERE e.id=? AND e.tenant_id=? AND e.actor_id=? AND e.dept_id=?",id,a.tenantId(),a.userId(),a.deptId());
  if(rows.size()!=1||!verdict.equals(rows.get(0).get("verdict"))||!citation.equals(rows.get(0).get("citation_verdict")))throw new cn.iocoder.yudao.framework.common.exception.ServiceException(409,"反馈不可用或已记录");
 }
 public List<Map<String,Object>> knowledgeMetrics(){
  var a=access.current();
  return jdbc.queryForList("SELECT f.verdict,f.citation_verdict,COUNT(*) AS sample_count FROM seed_assistant_knowledge_feedback f JOIN seed_assistant_execution e ON e.id=f.execution_id WHERE e.tenant_id=? AND e.actor_id=? AND e.dept_id=? AND e.started_at>=CURRENT_TIMESTAMP(3)-INTERVAL 7 DAY GROUP BY f.verdict,f.citation_verdict",a.tenantId(),a.userId(),a.deptId());
 }
 public Map<String,Object> routeMetrics(){
  var a=access.current();
  var rows=jdbc.queryForList("""
   SELECT f.predicted_skill,f.selected_skill,COUNT(*) AS sample_count
   FROM seed_assistant_route_feedback f JOIN seed_assistant_execution e ON e.id=f.execution_id
   WHERE e.tenant_id=? AND e.actor_id=? AND e.dept_id=? AND e.operation='plan'
     AND e.status='SUCCEEDED' AND e.started_at>=CURRENT_TIMESTAMP(3)-INTERVAL 7 DAY
   GROUP BY f.predicted_skill,f.selected_skill ORDER BY f.predicted_skill,f.selected_skill
   """,a.tenantId(),a.userId(),a.deptId());
  long total=0,matched=0,clarified=0;
  for(var row:rows){
   long count=((Number)row.get("sample_count")).longValue();
   total+=count;
   if("CLARIFY".equals(row.get("predicted_skill")))clarified+=count;
   else if(java.util.Objects.equals(row.get("predicted_skill"),row.get("selected_skill")))matched+=count;
  }
  var result=new java.util.LinkedHashMap<String,Object>();
  result.put("feedbackCount",total);result.put("matchedCount",matched);
  result.put("clarifiedCount",clarified);result.put("correctedCount",total-matched-clarified);
  result.put("agreementRate",total==clarified?null:(double)matched/(total-clarified));
  result.put("pairs",rows);
  return result;
 }
 public List<Map<String,Object>> metrics(){
  var actor=access.current();
  return jdbc.queryForList("""
   SELECT operation,COUNT(*) AS total,
    SUM(CASE WHEN status='SUCCEEDED' THEN 1 ELSE 0 END) AS returned_count,
    SUM(CASE WHEN status='FAILED' THEN 1 ELSE 0 END) AS failed_count,
    SUM(CASE WHEN status='RUNNING' AND started_at < CURRENT_TIMESTAMP(3)-INTERVAL 10 MINUTE THEN 1 ELSE 0 END) AS unknown_count,
    SUM(CASE WHEN status='RUNNING' AND started_at >= CURRENT_TIMESTAMP(3)-INTERVAL 10 MINUTE THEN 1 ELSE 0 END) AS running_count,
    AVG(CASE WHEN status='SUCCEEDED' THEN duration_ms END) AS avg_return_ms
   FROM seed_assistant_execution
   WHERE tenant_id=? AND actor_id=? AND dept_id=? AND started_at >= CURRENT_TIMESTAMP(3)-INTERVAL 7 DAY
   GROUP BY operation ORDER BY operation
   """,actor.tenantId(),actor.userId(),actor.deptId());
 }
 public List<Map<String,Object>> recent(){
  var actor=access.current();
  return jdbc.queryForList("SELECT CAST(id AS CHAR) AS id,operation,CASE WHEN status='RUNNING' AND started_at < CURRENT_TIMESTAMP(3) - INTERVAL 10 MINUTE THEN 'UNKNOWN' ELSE status END AS status,started_at,finished_at,duration_ms FROM seed_assistant_execution WHERE tenant_id=? AND actor_id=? AND dept_id=? ORDER BY id DESC LIMIT 50",actor.tenantId(),actor.userId(),actor.deptId());
 }
}
