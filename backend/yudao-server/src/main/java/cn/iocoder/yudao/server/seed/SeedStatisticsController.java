package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.format.annotation.DateTimeFormat;
import java.time.LocalDate;
import java.util.Map;
@RestController
@RequestMapping("/seed/statistics")
public class SeedStatisticsController {
 private final SeedBusinessQueryService query;
 public SeedStatisticsController(SeedBusinessQueryService query){this.query=query;}
 @GetMapping
 public CommonResult<Map<String,Object>> statistics(@RequestParam("kind") String kind,
 @RequestParam("start") @DateTimeFormat(iso=DateTimeFormat.ISO.DATE) LocalDate start,
 @RequestParam("end") @DateTimeFormat(iso=DateTimeFormat.ISO.DATE) LocalDate end){
 return CommonResult.success(SeedErrors.invoke(()->query.statistics(kind,start,end)));
 }
}
