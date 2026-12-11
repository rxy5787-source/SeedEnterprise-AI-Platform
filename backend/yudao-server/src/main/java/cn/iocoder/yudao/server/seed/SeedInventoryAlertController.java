package cn.iocoder.yudao.server.seed;

import cn.iocoder.yudao.framework.common.pojo.CommonResult;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import java.math.BigDecimal;

@RestController
@RequestMapping("/seed/warehouses/{id}/alert-rule")
public class SeedInventoryAlertController {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    public SeedInventoryAlertController(JdbcTemplate jdbc,SeedAccess access){this.jdbc=jdbc;this.access=access;}
    public record Rule(String minAvailable,String maxOnHand,boolean enabled,int version){}
    public record Change(String minAvailable,String maxOnHand,boolean enabled,int expectedVersion){}
    private SeedAccess.Actor authorize(long id,boolean lock){
        var a=access.require("warehouse:write");
        if(id<=0)throw new IllegalArgumentException("INVALID_INPUT");
        var rows=jdbc.queryForList("SELECT id FROM seed_warehouse WHERE tenant_id=? AND dept_id=? AND id=?"+(lock?" FOR UPDATE":""),a.tenantId(),a.deptId(),id);
        if(rows.isEmpty())throw new AccessDeniedException("Warehouse unavailable");
        return a;
    }
    private Rule read(SeedAccess.Actor a,long id){
        var rows=jdbc.queryForList("SELECT min_available,max_on_hand,enabled,version FROM seed_inventory_alert_rule WHERE tenant_id=? AND dept_id=? AND warehouse_id=?",a.tenantId(),a.deptId(),id);
        if(rows.isEmpty())return new Rule(null,null,false,0);
        var r=rows.get(0);
        return new Rule(r.get("min_available")==null?null:r.get("min_available").toString(),r.get("max_on_hand")==null?null:r.get("max_on_hand").toString(),Boolean.TRUE.equals(r.get("enabled"))||(r.get("enabled") instanceof Number n&&n.intValue()==1),((Number)r.get("version")).intValue());
    }
    private BigDecimal quantity(String s){
        if(s==null||s.isBlank())return null;
        if(!s.matches("[0-9]{1,15}(\\.[0-9]{1,3})?"))throw new IllegalArgumentException("INVALID_INPUT");
        return new BigDecimal(s);
    }
    @GetMapping
    public CommonResult<Rule> get(@PathVariable("id") long id){
        return CommonResult.success(SeedErrors.invoke(()->read(authorize(id,false),id)));
    }
    @PutMapping
    @Transactional
    public CommonResult<Rule> update(@PathVariable("id") long id,@RequestBody Change b){
        return CommonResult.success(SeedErrors.invoke(()->{
            var a=authorize(id,true);
            if(b==null||b.expectedVersion()<0)throw new IllegalArgumentException("INVALID_INPUT");
            var min=quantity(b.minAvailable());var max=quantity(b.maxOnHand());
            if((b.enabled()&&min==null&&max==null)||(min!=null&&max!=null&&min.compareTo(max)>0))throw new IllegalArgumentException("INVALID_INPUT");
            var current=read(a,id);
            SeedRules.version(current.version(),b.expectedVersion());
            if(current.version()==0){
                jdbc.update("INSERT INTO seed_inventory_alert_rule(tenant_id,dept_id,warehouse_id,min_available,max_on_hand,enabled,version,updated_by) VALUES(?,?,?,?,?,?,1,?)",a.tenantId(),a.deptId(),id,min,max,b.enabled(),a.userId());
            }else{
                int n=jdbc.update("UPDATE seed_inventory_alert_rule SET min_available=?,max_on_hand=?,enabled=?,version=version+1,updated_by=? WHERE tenant_id=? AND dept_id=? AND warehouse_id=? AND version=?",min,max,b.enabled(),a.userId(),a.tenantId(),a.deptId(),id,b.expectedVersion());
                if(n!=1)throw new IllegalArgumentException("VERSION_CONFLICT");
            }
            return read(a,id);
        }));
    }
}
