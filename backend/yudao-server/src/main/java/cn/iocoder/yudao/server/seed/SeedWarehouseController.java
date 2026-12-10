package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import org.springframework.web.bind.annotation.*;
@RestController
@RequestMapping("/seed")
public class SeedWarehouseController {
    private final SeedWarehouseService service;
    public SeedWarehouseController(SeedWarehouseService service){this.service=service;}
    @PostMapping("/warehouses")
    public CommonResult<String> create(@RequestHeader("Idempotency-Key") String key,@RequestBody SeedWarehouseService.Warehouse body){
        return CommonResult.success(SeedErrors.invoke(()->service.create(key,body)));
    }
    @PostMapping("/releases/{id}/receipts")
    public CommonResult<String> receive(@PathVariable("id") long id,@RequestHeader("Idempotency-Key") String key,@RequestBody SeedWarehouseService.Receipt body){
        return CommonResult.success(SeedErrors.invoke(()->service.receive(key,id,body)));
    }
}
