package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;
import java.net.URI;
import java.net.http.*;
import java.time.Duration;
import java.util.*;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;

@RestController
@RequestMapping("/seed/reports")
public class SeedQualityAnalysisController {
 private final SeedAccess access;
 private final SeedBusinessQueryService query;
 private final JdbcTemplate jdbc;
 private final ObjectMapper json;
 private final HttpClient client=HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(3)).build();
 public SeedQualityAnalysisController(SeedAccess access,SeedBusinessQueryService query,JdbcTemplate jdbc,ObjectMapper json){this.access=access;this.query=query;this.jdbc=jdbc;this.json=json;}
 @PostMapping("/{id}/ai-analyses")
 public CommonResult<Map<String,Object>> analyze(@PathVariable("id") long id,@RequestHeader("Idempotency-Key") String key){
  return CommonResult.success(SeedErrors.invoke(()->execute(id,key)));
 }
 private Map<String,Object> execute(long id,String key){
  var actor=access.current();
  if(key==null||!key.matches("[a-z0-9-]{1,128}"))throw new IllegalArgumentException("INVALID_INPUT");
  var report=query.detail("reports",id);
  var standard=query.detail("standards",Long.parseLong(String.valueOf(report.get("standard_id"))));
  var metrics=new ArrayList<Map<String,Object>>();
  var items=(List<Map<String,Object>>)report.get("items");
  var standards=(List<Map<String,Object>>)standard.get("items");
  for(var item:items){
   var metric=new LinkedHashMap<String,Object>(item);
   metric.put("metricId",String.valueOf(item.get("id")));
   standards.stream().filter(s->Objects.equals(s.get("id"),item.get("standard_item_id"))).findFirst().ifPresent(s->metric.put("standard",s));
   metrics.add(metric);
  }
  var evidence=retrieve(actor,standard);
  var snapshot=Map.of("report",report,"metrics",metrics,"standard",standard,"evidence",evidence);
  String input,hash,evidenceJson;
  try{input=json.writeValueAsString(snapshot);evidenceJson=json.writeValueAsString(evidence);hash=HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(input.getBytes(StandardCharsets.UTF_8)));}
  catch(Exception e){throw new IllegalArgumentException("INVALID_INPUT");}
  if(input.getBytes(StandardCharsets.UTF_8).length>65536)throw new IllegalArgumentException("INVALID_INPUT");
  int version=((Number)report.get("version")).intValue();
  int inserted=jdbc.update("INSERT INTO seed_ai_execution(tenant_id,dept_id,actor_id,report_id,report_version,snapshot_hash,prompt_version,model,request_key,input_snapshot,evidence_json,status) VALUES(?,?,?,?,?,?,'quality-v2','qwen3:1.7b',?,?,?,'RUNNING') ON DUPLICATE KEY UPDATE id=id",actor.tenantId(),actor.deptId(),actor.userId(),id,version,hash,key,input,evidenceJson);
  var row=jdbc.queryForMap("SELECT id,report_id,report_version,snapshot_hash,status FROM seed_ai_execution WHERE tenant_id=? AND actor_id=? AND request_key=?",actor.tenantId(),actor.userId(),key);
  long execution=((Number)row.get("id")).longValue();
  if(((Number)row.get("report_id")).longValue()!=id||!hash.equals(row.get("snapshot_hash")))throw new IllegalArgumentException("INVALID_INPUT");
  if(inserted!=1)return read(id,execution);
  long start=System.nanoTime();
  String status="FAILED",error="MODEL_UNAVAILABLE",output=null;
  try{
   String token=System.getenv("SEED_AI_INTERNAL_TOKEN");
   if(token==null||token.length()<32)throw new IllegalStateException();
   var req=HttpRequest.newBuilder(URI.create("http://127.0.0.1:48182/internal/quality/analyze")).timeout(Duration.ofSeconds(60)).header("Authorization","Bearer "+token).header("Content-Type","application/json").POST(HttpRequest.BodyPublishers.ofString(input)).build();
   var response=client.send(req,HttpResponse.BodyHandlers.ofInputStream());
   try(var stream=response.body()){
    byte[] bytes=stream.readNBytes(65537);
    if(response.statusCode()==200&&bytes.length<=65536){
     var result=json.readTree(bytes);
     if(result.path("output").isObject()&&"quality-v2".equals(result.path("promptVersion").asText())&&"qwen3:1.7b".equals(result.path("model").asText())){output=json.writeValueAsString(result.path("output"));status="SUCCEEDED";error=null;}
     else{status="INVALID_OUTPUT";error="INVALID_OUTPUT";}
    }
   }
   var current=query.detail("reports",id);
   if(((Number)current.get("version")).intValue()!=version){status="STALE";error="REPORT_CHANGED";output=null;}
  }catch(InterruptedException e){Thread.currentThread().interrupt();}
  catch(Exception e){status="FAILED";error="ANALYSIS_UNAVAILABLE";output=null;}
  jdbc.update("UPDATE seed_ai_execution SET status=?,error_code=?,output_json=?,elapsed_ms=?,finish_time=NOW() WHERE tenant_id=? AND id=? AND status='RUNNING'",status,error,output,(System.nanoTime()-start)/1000000,actor.tenantId(),execution);
  return read(id,execution);
 }
 @GetMapping("/{id}/ai-analyses/{execution}")
 public CommonResult<Map<String,Object>> detail(@PathVariable("id") long id,@PathVariable("execution") long execution){return CommonResult.success(SeedErrors.invoke(()->read(id,execution)));}
 private List<?> retrieve(SeedAccess.Actor actor,Map<String,Object> standard){
  String token=System.getenv("SEED_AI_INTERNAL_TOKEN");
  if(token==null||token.length()<32)return List.of();
  String question="种子质量检测及复核操作规范："+standard.get("name")+" "+standard.get("crop");
  try{
   var req=HttpRequest.newBuilder(URI.create("http://127.0.0.1:48182/internal/quality/evidence")).timeout(Duration.ofSeconds(60)).header("Authorization","Bearer "+token).header("Content-Type","application/json").POST(HttpRequest.BodyPublishers.ofString(json.writeValueAsString(Map.of("tenant",actor.tenantId(),"owner",actor.userId(),"department",actor.deptId(),"question",question)))).build();
   var response=client.send(req,HttpResponse.BodyHandlers.ofInputStream());
   try(var stream=response.body()){
    byte[] bytes=stream.readNBytes(65537);
    if(response.statusCode()!=200||bytes.length>65536)return List.of();
    var data=json.readValue(bytes,Map.class);
    if(data.get("evidence") instanceof List<?> list&&list.size()<=5)return list;
   }
  }catch(InterruptedException e){Thread.currentThread().interrupt();}
  catch(Exception e){return List.of();}
  return List.of();
 }
 private boolean evidenceAllowed(SeedAccess.Actor actor,Object stored){
  try{
   if(stored==null)return false;
   var evidence=json.readTree(String.valueOf(stored));
   if(!evidence.isArray()||evidence.size()>5)return false;
   if(evidence.isEmpty())return true;
   String token=System.getenv("SEED_AI_INTERNAL_TOKEN");
   if(token==null||token.length()<32)return false;
   var body=json.writeValueAsString(Map.of("tenant",actor.tenantId(),"owner",actor.userId(),"department",actor.deptId(),"evidence",evidence));
   var req=HttpRequest.newBuilder(URI.create("http://127.0.0.1:48182/internal/quality/authorize-evidence")).timeout(Duration.ofSeconds(10)).header("Authorization","Bearer "+token).header("Content-Type","application/json").POST(HttpRequest.BodyPublishers.ofString(body)).build();
   var response=client.send(req,HttpResponse.BodyHandlers.ofInputStream());
   try(var stream=response.body()){byte[] bytes=stream.readNBytes(1025);return response.statusCode()==200&&bytes.length<=1024&&json.readTree(bytes).path("allowed").isBoolean()&&json.readTree(bytes).path("allowed").asBoolean();}
  }catch(InterruptedException e){Thread.currentThread().interrupt();return false;}
  catch(Exception e){return false;}
 }
 private Map<String,Object> read(long id,long execution){
  var actor=access.current();var report=query.detail("reports",id);
  var row=jdbc.queryForMap("SELECT id,report_version,status,error_code,output_json,evidence_json,model,prompt_version,elapsed_ms,create_time,finish_time FROM seed_ai_execution WHERE tenant_id=? AND report_id=? AND id=? AND actor_id=?",actor.tenantId(),id,execution,actor.userId());
  row.put("id",String.valueOf(row.get("id")));
  if(!Objects.equals(String.valueOf(report.get("version")),String.valueOf(row.get("report_version")))){row.put("status","STALE");row.put("output_json",null);row.put("evidence_json",null);}
  if("SUCCEEDED".equals(row.get("status"))&&!evidenceAllowed(actor,row.get("evidence_json"))){row.put("status","STALE");row.put("error_code","EVIDENCE_ACCESS_UNAVAILABLE");row.put("output_json",null);row.put("evidence_json",null);}
  return row;
 }
 @GetMapping("/{id}/ai-analyses")
 public CommonResult<List<Map<String,Object>>> history(@PathVariable("id") long id){
  return CommonResult.success(SeedErrors.invoke(()->{var actor=access.current();query.detail("reports",id);return jdbc.queryForList("SELECT CAST(id AS CHAR) AS id,report_version,status,model,create_time FROM seed_ai_execution WHERE tenant_id=? AND report_id=? AND actor_id=? ORDER BY id DESC LIMIT 50",actor.tenantId(),id,actor.userId());}));
 }
 public record Feedback(String rating,String comment){}
 @PostMapping("/{id}/ai-analyses/{execution}/feedback")
 public CommonResult<Boolean> feedback(@PathVariable("id") long id,@PathVariable("execution") long execution,@RequestBody Feedback body){
  return CommonResult.success(SeedErrors.invoke(()->{var actor=access.current();var row=read(id,execution);if(body==null||body.rating()==null||!Set.of("HELPFUL","UNHELPFUL","INCORRECT").contains(body.rating())||body.comment()!=null&&body.comment().length()>2000||!"SUCCEEDED".equals(row.get("status")))throw new IllegalArgumentException("INVALID_INPUT");jdbc.update("INSERT INTO seed_ai_feedback(tenant_id,execution_id,actor_id,rating,comment) VALUES(?,?,?,?,?)",actor.tenantId(),execution,actor.userId(),body.rating(),body.comment());return true;}));
 }
}
