package cn.iocoder.yudao.server.seed;

import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;
import org.springframework.security.access.AccessDeniedException;
import java.net.URI;
import java.net.http.*;
import java.time.Duration;
import java.util.Map;

@RestController
@RequestMapping("/seed")
public class SeedDraftController {
    private final SeedAccess access;
    private final SeedAssistantRuntime runtime;
    private final JdbcTemplate jdbc;
    private final ObjectMapper json;
    private final HttpClient client=HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(3)).build();
    public SeedDraftController(SeedAccess access,JdbcTemplate jdbc,ObjectMapper json,SeedAssistantRuntime runtime){
        this.runtime=runtime;
        this.access=access;this.jdbc=jdbc;this.json=json;
    }
    public record Draft(long taskId,String text){}
    @PostMapping("/production-batches/{id}/ai-draft")
    public CommonResult<Map> draft(@PathVariable("id") long id,@RequestBody Draft body){
        return CommonResult.success(SeedErrors.invoke(()->generate(id,body)));
    }
    private Map generate(long id,Draft body){
        var actor=access.require("processing:complete");
        if(id<=0||body==null||body.taskId()<=0||body.text()==null||body.text().isBlank()||body.text().length()>8000)
            throw new IllegalArgumentException("INVALID_INPUT");
        authorize(actor,id,body.taskId());
        return loggedCall("processing",body.text(),()->authorize(access.require("processing:complete"),id,body.taskId()));
    }
    public record PlanDraft(String text){}
    @PostMapping("/plans/ai-draft")
    public CommonResult<Map> planDraft(@RequestBody PlanDraft body){
        return CommonResult.success(SeedErrors.invoke(()->{
            access.require("plan:write");
            if(body==null||body.text()==null||body.text().isBlank()||body.text().length()>8000)
                throw new IllegalArgumentException("INVALID_INPUT");
            return loggedCall("production",body.text(),()->access.require("plan:write"));
        }));
    }
    @PostMapping("/releases/{id}/ai-draft")
    public CommonResult<Map> receiptDraft(@PathVariable("id") long id,@RequestBody Draft body){
        return CommonResult.success(SeedErrors.invoke(()->{
            var actor=access.require("receipt:confirm");
            if(id<=0||body==null||body.taskId()<=0||body.text()==null||body.text().isBlank()||body.text().length()>8000)
                throw new IllegalArgumentException("INVALID_INPUT");
            authorizeTask(actor,id,body.taskId(),"release","receipt:confirm");
            return loggedCall("receipt",body.text(),()->authorizeTask(access.require("receipt:confirm"),id,body.taskId(),"release","receipt:confirm"));
        }));
    }
    @PostMapping("/plans/{id}/field-records/ai-draft")
    public CommonResult<Map> fieldDraft(@PathVariable("id") long id,@RequestBody Draft body){
        return CommonResult.success(SeedErrors.invoke(()->{
            var actor=access.require("harvest:complete");
            if(id<=0||body==null||body.taskId()<=0||body.text()==null||body.text().isBlank()||body.text().length()>8000)
                throw new IllegalArgumentException("INVALID_INPUT");
            authorizeTask(actor,id,body.taskId(),"plan","harvest:complete");
            return loggedCall("field_records",body.text(),()->authorizeTask(access.require("harvest:complete"),id,body.taskId(),"plan","harvest:complete"));
        }));
    }
    @PostMapping("/processing-batches/{id}/inspection/ai-draft")
    public CommonResult<Map> inspectionDraft(@PathVariable("id") long id,@RequestBody Draft body){
        return CommonResult.success(SeedErrors.invoke(()->{
            var actor=access.require("report:submit");
            if(id<=0||body==null||body.taskId()<=0||body.text()==null||body.text().isBlank()||body.text().length()>8000)
                throw new IllegalArgumentException("INVALID_INPUT");
            authorizeTask(actor,id,body.taskId(),"processing_batch","report:submit");
            return loggedCall("inspection",body.text(),()->authorizeTask(access.require("report:submit"),id,body.taskId(),"processing_batch","report:submit"));
        }));
    }
    @PostMapping("/processing-batches/{id}/inspection/document")
    public CommonResult<Map> inspectionDocument(@PathVariable("id") long id,
            @RequestParam("taskId") long taskId,
            @RequestParam("file") org.springframework.web.multipart.MultipartFile file){
        return CommonResult.success(SeedErrors.invoke(()->{
            var actor=access.require("report:submit");
            authorizeTask(actor,id,taskId,"processing_batch","report:submit");
            return extractDocument(file,()->authorizeTask(access.require("report:submit"),id,taskId,"processing_batch","report:submit"));
        }));
    }
    @PostMapping("/assistant/document")
    public CommonResult<Map> assistantDocument(@RequestParam("file") org.springframework.web.multipart.MultipartFile file){
        return runtime.execute("document",()->CommonResult.success(SeedErrors.invoke(()->{
            var actor=access.current();
            return extractDocument(file,()->{
                var current=access.current();
                if(current.userId()!=actor.userId()||current.tenantId()!=actor.tenantId()||current.deptId()!=actor.deptId())
                    throw new AccessDeniedException("Identity changed");
            });
        })));
    }
    private Map extractDocument(org.springframework.web.multipart.MultipartFile file,Runnable reauthorize){
            if(file.isEmpty()||file.getSize()>8L*1024*1024)throw new IllegalArgumentException("INVALID_INPUT");
            String name=file.getOriginalFilename();
            String ext=name==null?"":name.substring(name.lastIndexOf('.')+1).toLowerCase(java.util.Locale.ROOT);
            if(!java.util.Set.of("xlsx","docx","pdf","png","jpg","jpeg","txt","csv","tsv").contains(ext))
                throw new IllegalArgumentException("INVALID_INPUT");
            String token=System.getenv("SEED_AI_INTERNAL_TOKEN");
            if(token==null||token.length()<32)throw new IllegalArgumentException("INVALID_INPUT");
            try{
                var req=HttpRequest.newBuilder(URI.create("http://127.0.0.1:48182/internal/document/extract"))
                    .timeout(Duration.ofSeconds(60)).header("Authorization","Bearer "+token)
                    .header("X-Document-Name","document."+ext).header("Content-Type","application/octet-stream")
                    .POST(HttpRequest.BodyPublishers.ofByteArray(file.getBytes())).build();
                var response=client.send(req,HttpResponse.BodyHandlers.ofInputStream());
                try(var stream=response.body()){
                    byte[] bytes=stream.readNBytes(131073);
                    if(response.statusCode()!=200||bytes.length>131072)throw new IllegalArgumentException("INVALID_INPUT");
                    Map result=json.readValue(bytes,Map.class);
                    reauthorize.run();
                    return result;
                }
            }catch(InterruptedException e){Thread.currentThread().interrupt();throw new IllegalArgumentException("INVALID_INPUT");}
            catch(java.io.IOException e){throw new IllegalArgumentException("INVALID_INPUT");}
    }
    private Map loggedCall(String skill,String text,Runnable reauthorize){
        var actor=access.current();
        var holder=new org.springframework.jdbc.support.GeneratedKeyHolder();
        jdbc.update(connection->{
            var ps=connection.prepareStatement("INSERT INTO seed_skill_execution(tenant_id,dept_id,actor_id,skill,status) VALUES(?,?,?,?,'RUNNING')",java.sql.Statement.RETURN_GENERATED_KEYS);
            ps.setLong(1,actor.tenantId());ps.setLong(2,actor.deptId());ps.setLong(3,actor.userId());ps.setString(4,skill);return ps;
        },holder);
        long id=java.util.Objects.requireNonNull(holder.getKey()).longValue();
        long start=System.nanoTime();String status="FAILED";
        try{
            Map result=call(skill,text);
            reauthorize.run();
            if(!skill.equals(result.get("skill"))||!(result.get("fields") instanceof Map))throw new IllegalArgumentException("INVALID_INPUT");
            result.put("executionId",Long.toString(id));
            status="SUCCEEDED";return result;
        }finally{
            jdbc.update("UPDATE seed_skill_execution SET status=?,elapsed_ms=?,finish_time=NOW() WHERE tenant_id=? AND id=? AND status='RUNNING'",status,(System.nanoTime()-start)/1000000,actor.tenantId(),id);
        }
    }
    private Map call(String skill,String text){
        String token=System.getenv("SEED_AI_INTERNAL_TOKEN");
        if(token==null||token.length()<32)throw new IllegalArgumentException("INVALID_INPUT");
        try{
            var req=HttpRequest.newBuilder(URI.create("http://127.0.0.1:48182/internal/draft/generate"))
                .timeout(Duration.ofSeconds(60)).header("Authorization","Bearer "+token)
                .header("Content-Type","application/json")
                .POST(HttpRequest.BodyPublishers.ofString(json.writeValueAsString(Map.of("skill",skill,"text",text)))).build();
            var response=client.send(req,HttpResponse.BodyHandlers.ofInputStream());
            try(var stream=response.body()){
                byte[] bytes=stream.readNBytes(65537);
                if(response.statusCode()!=200||bytes.length>65536)throw new IllegalArgumentException("INVALID_INPUT");
                var result=json.readValue(bytes,Map.class);
                return result;
            }
        }catch(InterruptedException e){Thread.currentThread().interrupt();throw new IllegalArgumentException("INVALID_INPUT");}
        catch(java.io.IOException e){throw new IllegalArgumentException("INVALID_INPUT");}
    }
    private void authorize(SeedAccess.Actor actor,long id,long taskId){
        authorizeTask(actor,id,taskId,"production_batch","processing:complete");
    }
    private void authorizeTask(SeedAccess.Actor actor,long id,long taskId,String type,String action){
        var rows=jdbc.queryForList("SELECT candidate_role FROM seed_task WHERE tenant_id=? AND id=? AND biz_type=? AND biz_id=? AND action=? AND status='CLAIMED' AND assignee_id=? AND candidate_dept_id=?",actor.tenantId(),taskId,type,id,action,actor.userId(),actor.deptId());
        if(rows.size()!=1||!actor.roles().contains(rows.get(0).get("candidate_role")))throw new AccessDeniedException("Task unavailable");
    }
}
