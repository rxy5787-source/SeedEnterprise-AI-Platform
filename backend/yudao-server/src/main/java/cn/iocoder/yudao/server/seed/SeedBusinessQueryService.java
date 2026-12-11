package cn.iocoder.yudao.server.seed;
import org.springframework.stereotype.Service;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.access.AccessDeniedException;
import java.util.*;

@Service
public class SeedBusinessQueryService {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    public SeedBusinessQueryService(JdbcTemplate jdbc,SeedAccess access){this.jdbc=jdbc;this.access=access;}
    private record Resource(String table,String type,String fields,List<String> permissions){}
    private static Resource resource(String table,String type,String fields,String... permissions){
        return new Resource(table,type,fields,List.of(permissions));
    }
    private static final Map<String,Resource> RESOURCES=Map.ofEntries(
        Map.entry("plans",resource("seed_production_plan","plan","plan_no,variety_id,site_id,planned_qty,unit,start_date,end_date,status,revision,version","plan:write","plan:review","harvest:complete")),
        Map.entry("production-batches",resource("seed_production_batch","production_batch","batch_no,plan_id,harvest_qty,unit,harvest_date,status,version","harvest:complete","processing:complete")),
        Map.entry("processing-batches",resource("seed_processing_batch","processing_batch","batch_no,variety_id,input_qty,output_qty,loss_qty,loss_reason,unit,package_spec,processed_at,status,version","processing:complete","report:submit")),
        Map.entry("reports",resource("seed_quality_report","report","report_no,batch_id,standard_id,revision,previous_report_id,sample_no,tested_at,status,rule_result,version","report:submit","report:review")),
        Map.entry("standards",resource("seed_quality_standard","standard","code,name,crop,revision,source_ref,effective_date,expiry_date,status,version","standard:write","standard:activate","report:submit")),
        Map.entry("exceptions",resource("seed_quality_exception","exception","batch_id,report_id,reason,disposition,status,version","exception:handle","exception:decide")),
        Map.entry("releases",resource("seed_quality_release","release","batch_id,report_id,released_qty,unit,released_at,status,version","report:review","receipt:confirm")),
        Map.entry("warehouses",resource("seed_warehouse","warehouse","code,name,address,status,version","warehouse:write","receipt:confirm","inventory:read")),
        Map.entry("receipts",resource("seed_receipt","receipt","receipt_no,release_id,warehouse_id,qty,unit,received_at","receipt:confirm","inventory:read")),
        Map.entry("stock-transactions",resource("seed_stock_transaction","stock_transaction","lot_id,source_type,source_id,delta_qty,balance_after,occurred_at,operator_id","inventory:read")),
        Map.entry("inventory",resource("seed_inventory_lot","inventory","warehouse_id,processing_batch_id,unit,on_hand,reserved,status,version","inventory:read"))
    );
    public record Page(List<Map<String,Object>> items,String nextCursor){}
    private Resource resolve(String name){var r=RESOURCES.get(name);if(r==null)throw new IllegalArgumentException("INVALID_INPUT");return r;}
    private record Scope(String sql,List<Object> args){}
    private Scope scope(Resource r,SeedAccess.Actor a){
        if(access.allows(a,"demo:read")) {
            if("stock_transaction".equals(r.type())) return new Scope("(b.dept_id=? AND EXISTS (SELECT 1 FROM seed_inventory_lot l WHERE l.tenant_id=b.tenant_id AND l.id=b.lot_id AND l.dept_id=?))",List.of(a.deptId(),a.deptId()));
            return new Scope("(b.dept_id=?)",List.of(a.deptId()));
        }
        if("stock_transaction".equals(r.type())){
            if(!access.allows(a,"inventory:read"))throw new AccessDeniedException("Resource unavailable");
            return new Scope("(b.dept_id=? AND EXISTS (SELECT 1 FROM seed_inventory_lot l WHERE l.tenant_id=b.tenant_id AND l.id=b.lot_id AND l.dept_id=?))",List.of(a.deptId(),a.deptId()));
        }
        List<String> clauses=new ArrayList<>();
        List<Object> args=new ArrayList<>();
        if(r.permissions().stream().anyMatch(p->access.allows(a,p))){
            clauses.add("b.dept_id=?");args.add(a.deptId());
        }
        if("standard".equals(r.type())&&access.allows(a,"report:submit")) clauses.add("b.status='ACTIVE'");
        for(String action:r.permissions()){
            if(!access.allows(a,action)) continue;
            for(String role:a.roles()){
                clauses.add("EXISTS (SELECT 1 FROM seed_task t WHERE t.tenant_id=b.tenant_id AND t.biz_type=? AND t.biz_id=b.id AND t.action=? AND t.candidate_role=? AND t.candidate_dept_id=? AND t.assignee_id=? AND t.status IN ('CLAIMED','DONE'))");
                Collections.addAll(args,r.type(),action,role,a.deptId(),a.userId());
            }
        }
        if(clauses.isEmpty()) throw new AccessDeniedException("Resource unavailable");
        return new Scope("("+String.join(" OR ",clauses)+")",args);
    }
    private String projection(Resource r){
        return baseProjection(r)+switch(r.type()){
            case "report", "exception", "release" -> ", (SELECT p.batch_no FROM seed_processing_batch p WHERE p.tenant_id=b.tenant_id AND p.id=b.batch_id) AS batch_no";
            case "receipt", "inventory" -> ", (SELECT w.name FROM seed_warehouse w WHERE w.tenant_id=b.tenant_id AND w.id=b.warehouse_id) AS warehouse_name"+("inventory".equals(r.type())?", (SELECT p.batch_no FROM seed_processing_batch p WHERE p.tenant_id=b.tenant_id AND p.id=b.processing_batch_id) AS processing_batch_no":"");
            case "stock_transaction" -> ", (SELECT w.name FROM seed_inventory_lot l JOIN seed_warehouse w ON w.tenant_id=l.tenant_id AND w.id=l.warehouse_id WHERE l.tenant_id=b.tenant_id AND l.id=b.lot_id) AS warehouse_name, (SELECT p.batch_no FROM seed_inventory_lot l JOIN seed_processing_batch p ON p.tenant_id=l.tenant_id AND p.id=l.processing_batch_id WHERE l.tenant_id=b.tenant_id AND l.id=b.lot_id) AS processing_batch_no";
            default -> "";
        };
    }
    private String baseProjection(Resource r){if("plan".equals(r.type()))return "b.id,b."+r.fields().replace(",",",b.")+", (SELECT v.name FROM seed_variety v WHERE v.tenant_id=b.tenant_id AND v.id=b.variety_id) AS variety_name, (SELECT s.name FROM seed_site s WHERE s.tenant_id=b.tenant_id AND s.id=b.site_id) AS site_name";if("stock_transaction".equals(r.type()))return "b.id,b."+r.fields().replace(",",",b.")+", (SELECT l.warehouse_id FROM seed_inventory_lot l WHERE l.tenant_id=b.tenant_id AND l.id=b.lot_id) AS warehouse_id, (SELECT l.processing_batch_id FROM seed_inventory_lot l WHERE l.tenant_id=b.tenant_id AND l.id=b.lot_id) AS processing_batch_id";return "b.id,b."+r.fields().replace(",",",b.")+("production_batch".equals(r.type())?", b.harvest_qty-COALESCE((SELECT SUM(x.input_qty) FROM seed_batch_relation x WHERE x.tenant_id=b.tenant_id AND x.production_batch_id=b.id),0) AS remaining_qty":"")+("release".equals(r.type())?", b.released_qty-COALESCE((SELECT SUM(x.qty) FROM seed_receipt x WHERE x.tenant_id=b.tenant_id AND x.release_id=b.id),0) AS remaining_qty":"");}
    private Map<String,Object> safe(Map<String,Object> row){
        var result=new LinkedHashMap<String,Object>();
        row.forEach((k,v)->result.put(k,v!=null&&(k.equals("id")||k.endsWith("_id")||v instanceof java.math.BigDecimal)?v.toString():v));
        return result;
    }
    public Map<String,Object> statistics(String kind,java.time.LocalDate start,java.time.LocalDate end){
        if(start==null||end==null||end.isBefore(start)||java.time.temporal.ChronoUnit.DAYS.between(start,end)>366)
            throw new IllegalArgumentException("INVALID_INPUT");
        String resource,date,columns,group;
        switch(kind){
            case "production" -> {resource="plans";date="start_date";columns="b.status AS label,COUNT(*) AS count,SUM(b.planned_qty) AS planned_qty";group="b.status";}
            case "processing" -> {resource="processing-batches";date="processed_at";columns="b.status AS label,COUNT(*) AS count,SUM(b.input_qty) AS input_qty,SUM(b.output_qty) AS output_qty,SUM(b.loss_qty) AS loss_qty,ROUND(100*SUM(b.loss_qty)/NULLIF(SUM(b.input_qty),0),2) AS loss_rate";group="b.status";}
            case "quality" -> {resource="reports";date="tested_at";columns="b.rule_result AS label,COUNT(*) AS count";group="b.rule_result";}
            case "receipt" -> {resource="releases";date="released_at";columns="b.status AS label,COUNT(*) AS count,SUM(b.released_qty) AS released_qty";group="b.status";}
            default -> throw new IllegalArgumentException("INVALID_INPUT");
        }
        var actor=access.current();var r=resolve(resource);var scope=scope(r,actor);
        var args=new ArrayList<Object>(List.of(actor.tenantId(),start,end.plusDays(1)));args.addAll(scope.args());
        var rows=jdbc.queryForList("SELECT "+columns+" FROM "+r.table()+" b WHERE b.tenant_id=? AND b."+date+">=? AND b."+date+"<? AND "+scope.sql()+" GROUP BY "+group+" ORDER BY "+group,args.toArray()).stream().map(this::safe).toList();
        return Map.of("kind",kind,"start",start.toString(),"end",end.toString(),"rows",rows,"scope","当前账号授权记录","basis",date,"limitations",List.of("仅统计授权范围内记录","质量统计按报告版本计数，非去重批次合格率","放行统计按放行日期及当前状态，不等于期间实际入库量"));
    }
    public Page page(String name,long before,int limit){
        if(before<=0||limit<1||limit>100) throw new IllegalArgumentException("INVALID_INPUT");
        var a=access.current();var r=resolve(name);var s=scope(r,a);
        List<Object> args=new ArrayList<>(List.of(a.tenantId(),before));args.addAll(s.args());args.add(limit+1);
        var rows=jdbc.queryForList("SELECT "+projection(r)+" FROM "+r.table()+" b WHERE b.tenant_id=? AND b.id<? AND "+s.sql()+" ORDER BY b.id DESC LIMIT ?",args.toArray());
        boolean more=rows.size()>limit;
        var items=rows.stream().limit(limit).map(this::safe).toList();
        return new Page(items,more?(String)items.get(items.size()-1).get("id"):null);
    }
    public Map<String,Object> detail(String name,long id){
        if(id<=0)throw new IllegalArgumentException("INVALID_INPUT");
        var a=access.current();var r=resolve(name);var s=scope(r,a);
        List<Object> args=new ArrayList<>(List.of(a.tenantId(),id));args.addAll(s.args());
        var result=safe(jdbc.queryForMap("SELECT "+projection(r)+" FROM "+r.table()+" b WHERE b.tenant_id=? AND b.id=? AND "+s.sql(),args.toArray()));
        if("standard".equals(r.type())) result.put("items",jdbc.queryForList("SELECT id,metric_code,metric_name,unit,min_value,max_value,CAST(required AS UNSIGNED) AS required FROM seed_quality_standard_item WHERE tenant_id=? AND standard_id=? ORDER BY id",a.tenantId(),id).stream().map(this::safe).toList());
        if("report".equals(r.type())) result.put("items",jdbc.queryForList("SELECT id,standard_item_id,measured_value,unit,rule_result FROM seed_quality_item WHERE tenant_id=? AND report_id=? ORDER BY id",a.tenantId(),id).stream().map(this::safe).toList());
        return result;
    }
}
