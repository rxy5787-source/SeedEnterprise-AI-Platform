package cn.iocoder.yudao.server.seed;
import org.springframework.stereotype.Service;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.sql.Statement;
import java.util.*;

@Service
public class SeedQualityStandardService {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    private final SeedIdempotency idem;
    private final SeedWorkflow workflow;
    private final ObjectMapper json;
    public SeedQualityStandardService(JdbcTemplate jdbc,SeedAccess access,SeedIdempotency idem,SeedWorkflow workflow,ObjectMapper json){
        this.jdbc=jdbc;this.access=access;this.idem=idem;this.workflow=workflow;this.json=json;
    }
    public record Item(String code,String name,String unit,String min,String max,boolean required){}
    public record Standard(String code,String name,String crop,int revision,String sourceRef,LocalDate effectiveDate,LocalDate expiryDate,List<Item> items){}
    static BigDecimal metric(String value){
        if(value==null||!value.matches("-?[0-9]{1,12}(\\.[0-9]{1,6})?")) throw new IllegalArgumentException("INVALID_INPUT");
        return new BigDecimal(value);
    }
    private static boolean valid(String value,int max){return value!=null&&!value.isBlank()&&value.length()<=max;}
    public String create(String key,Standard b){
        if(b==null||!valid(b.code(),64)||!valid(b.name(),128)||!valid(b.crop(),64)||!valid(b.sourceRef(),255)||b.revision()<1||b.effectiveDate()==null||
            (b.expiryDate()!=null&&b.expiryDate().isBefore(b.effectiveDate()))||b.items()==null||b.items().isEmpty()||b.items().size()>100)
            throw new IllegalArgumentException("INVALID_INPUT");
        Set<String> codes=new HashSet<>();
        boolean required=false;
        for(Item i:b.items()){
            if(i==null||!valid(i.code(),64)||!valid(i.name(),128)||!valid(i.unit(),16)||!codes.add(i.code().toLowerCase(Locale.ROOT))||(i.min()==null&&i.max()==null))
                throw new IllegalArgumentException("INVALID_INPUT");
            BigDecimal min=i.min()==null?null:metric(i.min()),max=i.max()==null?null:metric(i.max());
            if(min!=null&&max!=null&&min.compareTo(max)>0) throw new IllegalArgumentException("INVALID_INPUT");
            required|=i.required();
        }
        if(!required) throw new IllegalArgumentException("STANDARD_INVALID");
        var a=access.require("standard:write");
        return idem.execute("standard:write",key,encode(b),()->access.require("standard:write"),()->{
            var holder=new GeneratedKeyHolder();
            jdbc.update(c->{var ps=c.prepareStatement("INSERT INTO seed_quality_standard(tenant_id,dept_id,creator,code,name,crop,revision,source_ref,effective_date,expiry_date,status) VALUES(?,?,?,?,?,?,?,?,?,?,'DRAFT')",Statement.RETURN_GENERATED_KEYS);
                Object[] args={a.tenantId(),a.deptId(),Long.toString(a.userId()),b.code(),b.name(),b.crop(),b.revision(),b.sourceRef(),java.sql.Date.valueOf(b.effectiveDate()),b.expiryDate()==null?null:java.sql.Date.valueOf(b.expiryDate())};
                for(int i=0;i<args.length;i++)ps.setObject(i+1,args[i]);return ps;},holder);
            long id=Objects.requireNonNull(holder.getKey()).longValue();
            for(Item i:b.items()) jdbc.update("INSERT INTO seed_quality_standard_item(tenant_id,dept_id,creator,standard_id,metric_code,metric_name,unit,min_value,max_value,required) VALUES(?,?,?,?,?,?,?,?,?,?)",
                a.tenantId(),a.deptId(),Long.toString(a.userId()),id,i.code(),i.name(),i.unit(),i.min()==null?null:metric(i.min()),i.max()==null?null:metric(i.max()),i.required());
            workflow.history("standard:write",a.deptId(),"standard",id,"create",null,"DRAFT",null);
            return Long.toString(id);
        });
    }
    public String activate(String key,long id,int version){
        var a=access.require("standard:activate");
        return idem.execute("standard:activate",key,encode(List.of(id,version)),()->{
            Long dept=jdbc.queryForObject("SELECT dept_id FROM seed_quality_standard WHERE tenant_id=? AND id=?",Long.class,a.tenantId(),id);
            access.requireOwnDepartment(a,a.tenantId(),Objects.requireNonNull(dept));
        },()->{
            var row=jdbc.queryForMap("SELECT status,version,dept_id FROM seed_quality_standard WHERE tenant_id=? AND id=? FOR UPDATE",a.tenantId(),id);
            access.requireOwnDepartment(a,a.tenantId(),((Number)row.get("dept_id")).longValue());
            SeedRules.version(((Number)row.get("version")).intValue(),version);
            if(!"DRAFT".equals(row.get("status"))) throw new IllegalArgumentException("STATE_CONFLICT");
            int n=jdbc.update("UPDATE seed_quality_standard SET status='ACTIVE',version=version+1,updater=? WHERE tenant_id=? AND id=? AND version=?",Long.toString(a.userId()),a.tenantId(),id,version);
            if(n!=1) throw new IllegalArgumentException("VERSION_CONFLICT");
            workflow.history("standard:activate",a.deptId(),"standard",id,"activate","DRAFT","ACTIVE",null);
            return Long.toString(id);
        });
    }
    private String encode(Object value){
        try{return json.writeValueAsString(value);}catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new IllegalArgumentException("INVALID_INPUT",e);}
    }
}
