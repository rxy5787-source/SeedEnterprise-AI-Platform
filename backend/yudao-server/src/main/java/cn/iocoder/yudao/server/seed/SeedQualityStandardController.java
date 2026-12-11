package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import org.springframework.web.bind.annotation.*;
@RestController
@RequestMapping("/seed/standards")
public class SeedQualityStandardController {
    private final SeedQualityStandardService service;
    public SeedQualityStandardController(SeedQualityStandardService service){this.service=service;}
    public record Version(int expectedVersion){}
    @PostMapping
    public CommonResult<String> create(@RequestHeader("Idempotency-Key") String key,@RequestBody SeedQualityStandardService.Standard body){
        return CommonResult.success(SeedErrors.invoke(()->service.create(key,body)));
    }
    @PostMapping("/{id}/activate")
    public CommonResult<String> activate(@PathVariable("id") long id,@RequestHeader("Idempotency-Key") String key,@RequestBody Version body){
        return CommonResult.success(SeedErrors.invoke(()->service.activate(key,id,body.expectedVersion())));
    }
}
