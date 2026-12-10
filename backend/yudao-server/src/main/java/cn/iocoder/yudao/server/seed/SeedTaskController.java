package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import org.springframework.web.bind.annotation.*;
@RestController
@RequestMapping("/seed/tasks")
public class SeedTaskController {
    private final SeedTaskService service;
    public SeedTaskController(SeedTaskService service){this.service=service;}
    public record Version(int expectedVersion){}
    public record Assign(int expectedVersion,long assigneeId,String reason){}
    public record Transfer(int expectedVersion,String reason){}
    @GetMapping("/page")
    public CommonResult<SeedTaskService.TaskPage> page(@RequestParam(defaultValue="mine") String scope,@RequestParam(defaultValue="9223372036854775807") long before,@RequestParam(defaultValue="20") int limit){
        return CommonResult.success(SeedErrors.invoke(()->service.page(scope,before,limit)));
    }
    @PostMapping("/{id}/claim")
    public CommonResult<Boolean> claim(@PathVariable("id") long id,@RequestBody Version b){
        return CommonResult.success(SeedErrors.invoke(()->{service.claim(id,b.expectedVersion());return true;}));
    }
    @PostMapping("/{id}/assign")
    public CommonResult<Boolean> assign(@PathVariable("id") long id,@RequestBody Assign b){
        return CommonResult.success(SeedErrors.invoke(()->{service.assign(id,b.expectedVersion(),b.assigneeId(),b.reason());return true;}));
    }
    @PostMapping("/{id}/transfer")
    public CommonResult<Boolean> transfer(@PathVariable("id") long id,@RequestBody Transfer b){
        return CommonResult.success(SeedErrors.invoke(()->{service.transfer(id,b.expectedVersion(),b.reason());return true;}));
    }
}
