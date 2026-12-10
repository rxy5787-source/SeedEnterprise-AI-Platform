package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import org.springframework.web.bind.annotation.*;
@RestController
@RequestMapping("/seed/plans")
public class SeedProductionController {
    private final SeedProductionService service;
    public SeedProductionController(SeedProductionService service){this.service=service;}
    @PostMapping
    public CommonResult<String> create(@RequestHeader("Idempotency-Key") String key,@RequestBody SeedProductionService.Plan body){
        return CommonResult.success(SeedErrors.invoke(()->service.create(key,body)));
    }
}
