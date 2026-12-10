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
 private final ObjectMapper json;
 private final HttpClient client=HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(3)).build();
 private static final Map<String,String> PERMISSIONS=Map.of("production","plan:write","processing","processing:complete","field_records","harvest:complete","inspection","report:submit","receipt","receipt:confirm");
 public SeedAssistantController(SeedAccess access,ObjectMapper json){this.access=access;this.json=json;}
 public record Intent(String text){}
 @PostMapping("/plan")
 public CommonResult<Map<String,Object>> plan(@RequestBody Intent body){
  return CommonResult.success(SeedErrors.invoke(()->{
   var actor=access.current();
   if(body==null||body.text()==null||body.text().isBlank()||body.text().length()>8000)throw new IllegalArgumentException("INVALID_INPUT");
   var allowed=PERMISSIONS.entrySet().stream().filter(e->access.allows(actor,e.getValue())).map(Map.Entry::getKey).sorted().toList();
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
     var options=allowed.stream().filter(k->access.allows(current,PERMISSIONS.get(k))).toList();
     var skill=result.path("skill");
     if(skill.isNull())return Map.<String,Object>of("status","CLARIFY","options",options);
     if(!skill.isTextual()||!options.contains(skill.asText()))throw new IllegalArgumentException("INVALID_INPUT");
     return Map.<String,Object>of("status","SELECTED","skill",skill.asText(),"options",options,"requiresTask",!skill.asText().equals("production"),"requiresHumanConfirmation",true);
    }
   }catch(InterruptedException e){Thread.currentThread().interrupt();throw new IllegalArgumentException("INVALID_INPUT");}
   catch(java.io.IOException e){throw new IllegalArgumentException("INVALID_INPUT");}
  }));
 }
}
