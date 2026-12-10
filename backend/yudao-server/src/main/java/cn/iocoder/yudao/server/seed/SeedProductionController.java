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

    @PostMapping("/{id}/submit")
    public CommonResult<String> submit(@PathVariable("id") long id,@RequestHeader("Idempotency-Key") String key,@RequestBody SeedProductionService.Submit body){
        return CommonResult.success(SeedErrors.invoke(()->service.submit(key,id,body)));
    }
    @PostMapping("/{id}/review")
    public CommonResult<String> review(@PathVariable("id") long id,@RequestHeader("Idempotency-Key") String key,@RequestBody SeedProductionService.Review body){
        return CommonResult.success(SeedErrors.invoke(()->service.review(key,id,body)));
    }

    @PostMapping("/{id}/harvest")
    public CommonResult<String> harvest(@PathVariable("id") long id,@RequestHeader("Idempotency-Key") String key,@RequestBody SeedProductionService.Harvest body){
        return CommonResult.success(SeedErrors.invoke(()->service.harvest(key,id,body)));
    }

    @PutMapping("/{id}")
    public CommonResult<String> edit(@PathVariable("id") long id,@RequestHeader("Idempotency-Key") String key,@RequestBody SeedProductionService.Edit body){
        return CommonResult.success(SeedErrors.invoke(()->service.edit(key,id,body)));
    }
}
