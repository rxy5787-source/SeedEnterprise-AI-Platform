package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.JsonNode;
import java.util.*;

@RestController
@RequestMapping("/seed/assistant/outcomes")
public class SeedAssistantOutcomeController {
 private final JdbcTemplate jdbc;
 private final SeedAccess access;
 private final ObjectMapper json;
 private static final Map<String,String> TABLES=Map.of("production","seed_assistant_plan_outcome","processing","seed_assistant_processing_outcome","receipt","seed_assistant_receipt_outcome","field_records","seed_assistant_harvest_outcome","inspection","seed_assistant_inspection_outcome");
 private static final Set<String> STATES=Set.of("UNCHANGED","CHANGED","NOT_EXTRACTED","REMOVED","RETAINED","UNMATCHED","DUPLICATE");
 public SeedAssistantOutcomeController(JdbcTemplate jdbc,SeedAccess access,ObjectMapper json){this.jdbc=jdbc;this.access=access;this.json=json;}
 private static void add(Map<String,Map<String,Long>> counts,String field,String state,long n){
  counts.computeIfAbsent(field,k->new TreeMap<>()).merge(state,n,Long::sum);
 }
 @GetMapping("/metrics")
 public CommonResult<List<Map<String,Object>>> metrics(){
  var a=access.current();
  List<Map<String,Object>> result=new ArrayList<>();
  for(var entry:TABLES.entrySet()){
   String skill=entry.getKey();
   var rows=jdbc.queryForList("SELECT o.comparison_json FROM "+entry.getValue()+" o JOIN seed_assistant_execution e ON e.id=o.execution_id JOIN seed_assistant_draft_snapshot d ON d.execution_id=e.id WHERE o.tenant_id=? AND e.tenant_id=? AND e.actor_id=? AND e.dept_id=? AND e.status='SUCCEEDED' AND d.skill=? AND o.created_at>=CURRENT_TIMESTAMP(3)-INTERVAL 7 DAY ORDER BY o.created_at DESC,o.execution_id DESC LIMIT 1001",a.tenantId(),a.tenantId(),a.userId(),a.deptId(),skill);
   Map<String,Map<String,Long>> counts=new TreeMap<>();
   long invalid=0;
   for(var row:rows.subList(0,Math.min(rows.size(),1000))){
    try{
     JsonNode root=json.readTree(String.valueOf(row.get("comparison_json")));
     if(root==null||!root.isObject()){invalid++;continue;}
     root.fields().forEachRemaining(f->{
      if(f.getValue().isTextual()&&STATES.contains(f.getValue().asText()))add(counts,f.getKey(),f.getValue().asText(),1);
      else if(f.getValue().isArray()&&Set.of("records","measurements").contains(f.getKey())){
       for(var item:f.getValue())item.fields().forEachRemaining(v->{if(!Set.of("standardItemId","originalIndex").contains(v.getKey())&&v.getValue().isTextual()&&STATES.contains(v.getValue().asText()))add(counts,f.getKey()+"."+v.getKey(),v.getValue().asText(),1);});
      }else if(Set.of("unmappedFinalRows","unmappedFinalMetrics").contains(f.getKey())&&f.getValue().isIntegralNumber()&&f.getValue().asLong()>=0)add(counts,f.getKey(),"UNMAPPED_FINAL",f.getValue().asLong());
     });
    }catch(com.fasterxml.jackson.core.JsonProcessingException ex){invalid++;}
   }
   result.add(Map.of("skill",skill,"samples",Math.min(rows.size(),1000),"truncated",rows.size()>1000,"invalidSamples",invalid,"fields",counts));
  }
  return CommonResult.success(result);
 }
}
