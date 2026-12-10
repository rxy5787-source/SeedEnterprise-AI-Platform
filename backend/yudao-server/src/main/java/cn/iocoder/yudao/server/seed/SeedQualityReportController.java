package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import org.springframework.web.bind.annotation.*;
@RestController
@RequestMapping("/seed")
public class SeedQualityReportController {
    private final SeedQualityReportService service;
    public SeedQualityReportController(SeedQualityReportService service){this.service=service;}
    @PostMapping("/processing-batches/{id}/reports")
    public CommonResult<String> submit(@PathVariable("id") long id,@RequestHeader("Idempotency-Key") String key,@RequestBody SeedQualityReportService.Report body){
        return CommonResult.success(SeedErrors.invoke(()->service.submit(key,id,body)));
    }

    @PostMapping("/reports/{id}/review")
    public CommonResult<String> review(@PathVariable("id") long id,@RequestHeader("Idempotency-Key") String key,@RequestBody SeedQualityReportService.Review body){
        return CommonResult.success(SeedErrors.invoke(()->service.review(key,id,body)));
    }
}
