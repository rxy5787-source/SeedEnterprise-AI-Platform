package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import org.springframework.web.bind.annotation.*;
@RestController
@RequestMapping("/seed/trace")
public class SeedTraceController {
    private final SeedTraceService service;
    public SeedTraceController(SeedTraceService service){this.service=service;}
    @GetMapping("/types")
    public CommonResult<java.util.List<String>> types(){return CommonResult.success(SeedErrors.invoke(service::types));}
    @GetMapping("/{id}")
    public CommonResult<SeedTraceService.Trace> trace(@PathVariable("id") long id,@RequestParam String type){
        return CommonResult.success(SeedErrors.invoke(()->service.trace(type,id)));
    }
}
