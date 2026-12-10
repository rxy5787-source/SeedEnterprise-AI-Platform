package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import org.springframework.web.bind.annotation.*;
@RestController
@RequestMapping("/seed/exceptions")
public class SeedQualityExceptionController {
    private final SeedQualityExceptionService service;
    public SeedQualityExceptionController(SeedQualityExceptionService service){this.service=service;}
    @PostMapping("/{id}/handle")
    public CommonResult<String> handle(@PathVariable("id") long id,@RequestHeader("Idempotency-Key") String key,@RequestBody SeedQualityExceptionService.Handle body){
        return CommonResult.success(SeedErrors.invoke(()->service.handle(key,id,body)));
    }
    @PostMapping("/{id}/decide")
    public CommonResult<String> decide(@PathVariable("id") long id,@RequestHeader("Idempotency-Key") String key,@RequestBody SeedQualityExceptionService.Decide body){
        return CommonResult.success(SeedErrors.invoke(()->service.decide(key,id,body)));
    }
}
