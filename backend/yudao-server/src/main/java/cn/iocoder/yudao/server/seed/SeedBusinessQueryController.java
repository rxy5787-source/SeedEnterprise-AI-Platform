package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import org.springframework.web.bind.annotation.*;
import java.util.Map;
@RestController
@RequestMapping("/seed")
public class SeedBusinessQueryController {
    private final SeedBusinessQueryService service;
    public SeedBusinessQueryController(SeedBusinessQueryService service){this.service=service;}
    @GetMapping("/{resource:plans|production-batches|processing-batches|reports|standards|exceptions|releases|warehouses|receipts|inventory}/page")
    public CommonResult<SeedBusinessQueryService.Page> page(@PathVariable("resource") String resource,@RequestParam(defaultValue="9223372036854775807") long before,@RequestParam(defaultValue="20") int limit){
        return CommonResult.success(SeedErrors.invoke(()->service.page(resource,before,limit)));
    }
    @GetMapping("/{resource:plans|production-batches|processing-batches|reports|standards|exceptions|releases|warehouses|receipts|inventory}/{id}")
    public CommonResult<Map<String,Object>> detail(@PathVariable("resource") String resource,@PathVariable("id") long id){
        return CommonResult.success(SeedErrors.invoke(()->service.detail(resource,id)));
    }
}
