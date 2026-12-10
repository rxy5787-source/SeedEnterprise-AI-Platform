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
}
