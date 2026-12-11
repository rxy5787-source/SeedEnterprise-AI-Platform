package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import org.springframework.web.bind.annotation.*;
@RestController
@RequestMapping("/seed/production-batches")
public class SeedProcessingController {
    private final SeedProcessingService service;
    public SeedProcessingController(SeedProcessingService service){this.service=service;}
    @PostMapping("/{id}/process")
    public CommonResult<String> process(@PathVariable("id") long id,@RequestHeader("Idempotency-Key") String key,@RequestBody SeedProcessingService.Process body){
        return CommonResult.success(SeedErrors.invoke(()->service.process(key,id,body)));
    }
}
