package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/seed")
public class SeedMasterController {
    private final SeedMasterService service;
    public SeedMasterController(SeedMasterService service){this.service=service;}
    @PostMapping("/varieties")
    public CommonResult<String> variety(@RequestHeader("Idempotency-Key") String key,@RequestBody SeedMasterService.Variety body){
        return CommonResult.success(SeedErrors.invoke(()->service.createVariety(key,body)));
    }
    @PostMapping("/sites")
    public CommonResult<String> site(@RequestHeader("Idempotency-Key") String key,@RequestBody SeedMasterService.Site body){
        return CommonResult.success(SeedErrors.invoke(()->service.createSite(key,body)));
    }
    @PostMapping("/varieties/{id}/activate")
    public CommonResult<String> activate(@RequestHeader("Idempotency-Key") String key,@PathVariable long id,@RequestBody Version body){
        return CommonResult.success(SeedErrors.invoke(()->service.activate(key,id,body.expectedVersion())));
    }
    public record Version(int expectedVersion) {}
    @GetMapping("/varieties/page")
    public CommonResult<?> varieties(@RequestParam(defaultValue="9223372036854775807") long before,@RequestParam(defaultValue="20") int limit){
        return CommonResult.success(SeedErrors.invoke(()->service.list(true,before,limit)));
    }
    @GetMapping("/sites/page")
    public CommonResult<?> sites(@RequestParam(defaultValue="9223372036854775807") long before,@RequestParam(defaultValue="20") int limit){
        return CommonResult.success(SeedErrors.invoke(()->service.list(false,before,limit)));
    }
}
