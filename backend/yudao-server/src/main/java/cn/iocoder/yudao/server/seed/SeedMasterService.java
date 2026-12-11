package cn.iocoder.yudao.server.seed;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Service;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.sql.Statement;
import java.util.Objects;

@Service
public class SeedMasterService {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    private final SeedIdempotency idem;
    private final SeedWorkflow workflow;
    private final ObjectMapper json;
    public SeedMasterService(JdbcTemplate jdbc,SeedAccess access,SeedIdempotency idem,SeedWorkflow workflow,ObjectMapper json) {
        this.jdbc=jdbc;this.access=access;this.idem=idem;this.workflow=workflow;this.json=json;
    }
    public record Variety(String code,String name,String crop) {}
    public record Site(String code,String name,String address) {}
    private static void required(String s,int max) {
        if(s==null||s.isBlank()||s.length()>max) throw new IllegalArgumentException("INVALID_INPUT");
    }
    private String payload(Object value) {
        try {return json.writeValueAsString(value);}
        catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new IllegalArgumentException("INVALID_INPUT",e);}
    }
    public String createVariety(String key,Variety v) {
        if(v==null) throw new IllegalArgumentException("INVALID_INPUT");
        required(v.code(),64);required(v.name(),128);required(v.crop(),64);
        var actor=access.require("variety:write");
        return idem.execute("variety:write",key,payload(v),()->access.require("variety:write"),()->{
            long id=insert("INSERT INTO seed_variety(tenant_id,dept_id,creator,code,name,crop,status,owner_id) VALUES(?,?,?,?,?,?,'DRAFT',?)",actor.tenantId(),actor.deptId(),Long.toString(actor.userId()),v.code(),v.name(),v.crop(),actor.userId());
            workflow.history("variety:write",actor.deptId(),"variety",id,"create",null,"DRAFT",null);
            return Long.toString(id);
        });
    }
    public String createSite(String key,Site v) {
        if(v==null) throw new IllegalArgumentException("INVALID_INPUT");
        required(v.code(),64);required(v.name(),128);required(v.address(),255);
        var actor=access.require("site:write");
        return idem.execute("site:write",key,payload(v),()->access.require("site:write"),()->{
            long id=insert("INSERT INTO seed_site(tenant_id,dept_id,creator,code,name,address,status) VALUES(?,?,?,?,?,?,'ACTIVE')",actor.tenantId(),actor.deptId(),Long.toString(actor.userId()),v.code(),v.name(),v.address());
            workflow.history("site:write",actor.deptId(),"site",id,"create",null,"ACTIVE",null);
            return Long.toString(id);
        });
    }
    public String activate(String key,long id,int version) {
        var actor=access.require("variety:activate");
        return idem.execute("variety:activate",key,id+":"+version,()->{
            var row=jdbc.queryForMap("SELECT dept_id FROM seed_variety WHERE tenant_id=? AND id=?",actor.tenantId(),id);
            access.requireOwnDepartment(actor,actor.tenantId(),((Number)row.get("dept_id")).longValue());
        },()->{
            int n=jdbc.update("UPDATE seed_variety SET status='ACTIVE',version=version+1,updater=? WHERE tenant_id=? AND dept_id=? AND id=? AND version=? AND status='DRAFT'",Long.toString(actor.userId()),actor.tenantId(),actor.deptId(),id,version);
            if(n!=1) throw new IllegalArgumentException("STATE_CONFLICT");
            workflow.history("variety:activate",actor.deptId(),"variety",id,"activate","DRAFT","ACTIVE",null);
            return Long.toString(id);
        });
    }
    public java.util.List<java.util.Map<String,Object>> list(boolean variety,long before,int limit) {
        var actor=access.current();
        if(limit<1||limit>100||before<=0) throw new IllegalArgumentException("INVALID_INPUT");
        boolean editor=access.allows(actor,variety?"variety:write":"site:write") || access.allows(actor,"demo:read");
        if(!editor&&!access.allows(actor,"plan:write")) throw new org.springframework.security.access.AccessDeniedException("Seed business access denied");
        String table=variety?"seed_variety":"seed_site";
        String columns=variety?"id,code,name,crop,status,version":"id,code,name,address,status,version";
        var rows=editor?jdbc.queryForList("SELECT "+columns+" FROM "+table+" WHERE tenant_id=? AND dept_id=? AND id<? ORDER BY id DESC LIMIT ?",actor.tenantId(),actor.deptId(),before,limit):jdbc.queryForList("SELECT "+columns+" FROM "+table+" WHERE tenant_id=? AND status='ACTIVE' AND id<? ORDER BY id DESC LIMIT ?",actor.tenantId(),before,limit);
        return rows.stream().map(row->{var copy=new java.util.LinkedHashMap<String,Object>(row);copy.put("id",String.valueOf(row.get("id")));return (java.util.Map<String,Object>)copy;}).toList();
    }
    private long insert(String sql,Object... values) {
        var key=new GeneratedKeyHolder();
        jdbc.update(c->{var p=c.prepareStatement(sql,Statement.RETURN_GENERATED_KEYS);
            for(int i=0;i<values.length;i++) p.setObject(i+1,values[i]);return p;},key);
        return Objects.requireNonNull(key.getKey()).longValue();
    }
}
