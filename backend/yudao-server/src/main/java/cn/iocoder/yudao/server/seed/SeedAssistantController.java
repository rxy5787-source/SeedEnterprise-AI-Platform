package cn.iocoder.yudao.server.seed;

import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.web.bind.annotation.*;
import java.net.URI;
import java.net.http.*;
import java.time.Duration;
import java.util.*;

@RestController
@RequestMapping("/seed/assistant")
public class SeedAssistantController {
 private final SeedAccess access;
 private final SeedAssistantRuntime runtime;
 private final ObjectMapper json;
 private final SeedTaskService tasks;
 private final SeedDraftController drafts;
 private final HttpClient client=HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(3)).build();
 private static final Map<String,String> PERMISSIONS=Map.of("production","plan:write","processing","processing:complete","field_records","harvest:complete","inspection","report:submit","receipt","receipt:confirm");
 public SeedAssistantController(SeedAccess access,ObjectMapper json,SeedTaskService tasks,SeedDraftController drafts,SeedAssistantRuntime runtime){this.runtime=runtime;this.access=access;this.json=json;this.tasks=tasks;this.drafts=drafts;}
 public record Intent(String text){}
 private static final Map<String,String> GUIDANCE=Map.of(
 "production","种子生产计划编制、生产基地与品种登记操作规范",
 "processing","种子加工登记、投入产出损耗记录及操作规范",
 "field_records","种子田间农事活动与采收记录操作规范",
 "inspection","种子质量检测报告、抽样与检验记录操作规范",
 "receipt","种子仓储入库、批次追溯与验收记录操作规范");
 @GetMapping("/skills/{skill}/guidance")
 public CommonResult<Map> guidance(@PathVariable("skill") String skill){
  return SeedErrors.invoke(()->{
   if(!GUIDANCE.containsKey(skill))throw new IllegalArgumentException("INVALID_INPUT");
   access.require(PERMISSIONS.get(skill));
   return knowledge(new Intent(GUIDANCE.get(skill)));
  });
 }
 @PostMapping("/knowledge")
 public CommonResult<Map> knowledge(@RequestBody Intent body){
  return runtime.execute("knowledge",()->CommonResult.success(SeedErrors.invoke(()->{
   var actor=access.current();
   if(body==null||body.text()==null||body.text().isBlank()||body.text().length()>500)throw new IllegalArgumentException("INVALID_INPUT");
   String token=System.getenv("SEED_AI_INTERNAL_TOKEN");
   if(token==null||token.length()<32)throw new IllegalArgumentException("INVALID_INPUT");
   try{
    var payload=Map.of("tenant",actor.tenantId(),"owner",actor.userId(),"department",actor.deptId(),"question",body.text());
    var req=HttpRequest.newBuilder(URI.create("http://127.0.0.1:48182/internal/assistant/knowledge")).timeout(Duration.ofSeconds(60)).header("Authorization","Bearer "+token).header("Content-Type","application/json").POST(HttpRequest.BodyPublishers.ofString(json.writeValueAsString(payload))).build();
    var response=client.send(req,HttpResponse.BodyHandlers.ofInputStream());
    try(var stream=response.body()){
     byte[] bytes=stream.readNBytes(131073);
     if(response.statusCode()!=200||bytes.length>131072)throw new IllegalArgumentException("INVALID_INPUT");
     var current=access.current();
     if(current.userId()!=actor.userId()||current.tenantId()!=actor.tenantId()||current.deptId()!=actor.deptId())throw new org.springframework.security.access.AccessDeniedException("Identity changed");
     Map result=json.readValue(bytes,Map.class);
     if(!(result.get("evidence") instanceof List<?> list)||list.size()>5)throw new IllegalArgumentException("INVALID_INPUT");
     return result;
    }
   }catch(InterruptedException e){Thread.currentThread().interrupt();throw new IllegalArgumentException("INVALID_INPUT");}
   catch(java.io.IOException e){throw new IllegalArgumentException("INVALID_INPUT");}
  })));
 }
 public record DraftRequest(String skill,String businessId,String taskId,String text,String sessionId){}
 @PostMapping("/draft")
 public CommonResult<Map> draft(@RequestBody DraftRequest body){
  return SeedErrors.invoke(()->{
   if(body==null||body.skill()==null||!PERMISSIONS.containsKey(body.skill())||body.text()==null||body.text().isBlank()||body.text().length()>8000)throw new IllegalArgumentException("INVALID_INPUT");
   access.require(PERMISSIONS.get(body.skill()));
   Long sessionId=body.sessionId()==null?null:positiveId(body.sessionId());
   if("production".equals(body.skill())){
    if(body.businessId()!=null||body.taskId()!=null)throw new IllegalArgumentException("INVALID_INPUT");
    return runtime.execute("draft",body.skill(),null,null,sessionId,()->drafts.planDraft(new SeedDraftController.PlanDraft(body.text())));
   }
   long id=positiveId(body.businessId()),task=positiveId(body.taskId());
   var request=new SeedDraftController.Draft(task,body.text());
   return runtime.execute("draft",body.skill(),id,task,sessionId,()->switch(body.skill()){
    case "processing" -> drafts.draft(id,request);
    case "receipt" -> drafts.receiptDraft(id,request);
    case "field_records" -> drafts.fieldDraft(id,request);
    case "inspection" -> drafts.inspectionDraft(id,request);
    default -> throw new IllegalArgumentException("INVALID_INPUT");
   });
  });
 }
 private long positiveId(String value){
  if(value==null||!value.matches("[1-9][0-9]{0,18}"))throw new IllegalArgumentException("INVALID_INPUT");
  try{return Long.parseLong(value);}catch(NumberFormatException e){throw new IllegalArgumentException("INVALID_INPUT");}
 }
 private static final Map<String,String> TYPES=Map.of("processing","production_batch","field_records","plan","inspection","processing_batch","receipt","release");
 @GetMapping("/skills/{skill}/tasks")
 public CommonResult<Map<String,Object>> candidates(@PathVariable("skill") String skill,@RequestParam(value="before",defaultValue="9223372036854775807") long before){
  return CommonResult.success(SeedErrors.invoke(()->buildPlan(skill,List.of(skill),before)));
 }
 private Map<String,Object> buildPlan(String skill,List<String> options,long before){
  access.current();
  if("knowledge".equals(skill))return Map.of("status","READY_FOR_KNOWLEDGE","skill",skill,"options",options,"requiresTask",false);
  String permission=PERMISSIONS.get(skill);
  if(permission==null||before<=0)throw new IllegalArgumentException("INVALID_INPUT");
  access.require(permission);
  if("production".equals(skill))return Map.of("status","READY_FOR_DRAFT","skill",skill,"options",options,"requiresTask",false,"requiresHumanConfirmation",true);
  var page=tasks.page("mine",before,100);
  var candidates=page.items().stream().filter(row->permission.equals(row.get("action"))&&TYPES.get(skill).equals(row.get("biz_type"))).map(row->Map.of("taskId",row.get("id"),"businessId",row.get("biz_id"),"businessType",row.get("biz_type"),"taskVersion",row.get("version"))).toList();
  var plan=new LinkedHashMap<String,Object>();
  plan.put("status",candidates.isEmpty()?(page.nextCursor()==null?"NO_CLAIMED_TASK":"MORE_TASKS_AVAILABLE"):"SELECT_TASK");
  plan.put("skill",skill);plan.put("options",options);plan.put("requiresTask",true);plan.put("requiresHumanConfirmation",true);
  plan.put("candidates",candidates);plan.put("nextCursor",page.nextCursor());
  plan.put("instruction","请选择本人已领取的业务任务；系统不会自动领取或提交任务");
  return plan;
 }
 public record RouteFeedback(String executionId,String selectedSkill){}
 @PostMapping("/route-feedback")
 public CommonResult<Boolean> routeFeedback(@RequestBody RouteFeedback body){
  return SeedErrors.invoke(()->{
   if(body==null||body.selectedSkill()==null)throw new IllegalArgumentException("INVALID_INPUT");
   if("knowledge".equals(body.selectedSkill()))access.current();
   else{
    String permission=PERMISSIONS.get(body.selectedSkill());
    if(permission==null)throw new IllegalArgumentException("INVALID_INPUT");
    access.require(permission);
   }
   runtime.routeFeedback(positiveId(body.executionId()),body.selectedSkill());
   return CommonResult.success(true);
  });
 }
 public record KnowledgeFeedback(String executionId,String verdict,String citationVerdict){}
 @PostMapping("/knowledge-feedback")
 public CommonResult<Boolean> knowledgeFeedback(@RequestBody KnowledgeFeedback body){
  return SeedErrors.invoke(()->{
   if(body==null||body.verdict()==null||body.citationVerdict()==null)throw new IllegalArgumentException("INVALID_INPUT");
   runtime.knowledgeFeedback(positiveId(body.executionId()),body.verdict(),body.citationVerdict());
   return CommonResult.success(true);
  });
 }
 @GetMapping("/knowledge-metrics")
 public CommonResult<List<Map<String,Object>>> knowledgeMetrics(){return CommonResult.success(runtime.knowledgeMetrics());}
 @GetMapping("/route-metrics")
 public CommonResult<Map<String,Object>> routeMetrics(){return CommonResult.success(runtime.routeMetrics());}
 @GetMapping("/metrics")
 public CommonResult<List<Map<String,Object>>> metrics(){return CommonResult.success(runtime.metrics());}
 @GetMapping("/executions")
 public CommonResult<List<Map<String,Object>>> executions(){return CommonResult.success(runtime.recent());}
 @PostMapping("/plan")
 public CommonResult<Map<String,Object>> plan(@RequestBody Intent body){
  return runtime.execute("plan",()->CommonResult.success(SeedErrors.invoke(()->{
   var actor=access.current();
   if(body==null||body.text()==null||body.text().isBlank()||body.text().length()>8000)throw new IllegalArgumentException("INVALID_INPUT");
   var allowed=new ArrayList<>(PERMISSIONS.entrySet().stream().filter(e->access.allows(actor,e.getValue())).map(Map.Entry::getKey).sorted().toList());
   allowed.add("knowledge");
   if(allowed.isEmpty())return Map.<String,Object>of("status","NO_AVAILABLE_SKILL","options",allowed);
   String token=System.getenv("SEED_AI_INTERNAL_TOKEN");
   if(token==null||token.length()<32)throw new IllegalArgumentException("INVALID_INPUT");
   try{
    var req=HttpRequest.newBuilder(URI.create("http://127.0.0.1:48182/internal/assistant/route")).timeout(Duration.ofSeconds(35)).header("Authorization","Bearer "+token).header("Content-Type","application/json").POST(HttpRequest.BodyPublishers.ofString(json.writeValueAsString(Map.of("text",body.text(),"allowed",allowed)))).build();
    var response=client.send(req,HttpResponse.BodyHandlers.ofInputStream());
    try(var stream=response.body()){
     byte[] bytes=stream.readNBytes(8193);
     if(response.statusCode()!=200||bytes.length>8192)throw new IllegalArgumentException("INVALID_INPUT");
     var result=json.readTree(bytes);
     var current=access.current();
     if(current.userId()!=actor.userId()||current.tenantId()!=actor.tenantId()||current.deptId()!=actor.deptId())throw new org.springframework.security.access.AccessDeniedException("Identity changed");
     var options=allowed.stream().filter(k->"knowledge".equals(k)||access.allows(current,PERMISSIONS.get(k))).toList();
     var skill=result.path("skill");
     if(skill.isNull())return Map.<String,Object>of("status","CLARIFY","options",options);
     if(!skill.isTextual()||!options.contains(skill.asText()))throw new IllegalArgumentException("INVALID_INPUT");
     return buildPlan(skill.asText(),options,Long.MAX_VALUE);
    }
   }catch(InterruptedException e){Thread.currentThread().interrupt();throw new IllegalArgumentException("INVALID_INPUT");}
   catch(java.io.IOException e){throw new IllegalArgumentException("INVALID_INPUT");}
  })));
 }
}
