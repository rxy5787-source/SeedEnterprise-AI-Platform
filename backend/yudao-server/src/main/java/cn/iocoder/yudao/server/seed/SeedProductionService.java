package cn.iocoder.yudao.server.seed;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Service;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.time.LocalDate;
import java.sql.Statement;
import java.util.Objects;

@Service
public class SeedProductionService {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    private final SeedIdempotency idem;
    private final SeedWorkflow workflow;
    private final ObjectMapper json;
    public SeedProductionService(JdbcTemplate jdbc,SeedAccess access,SeedIdempotency idem,SeedWorkflow workflow,ObjectMapper json){
        this.jdbc=jdbc;this.access=access;this.idem=idem;this.workflow=workflow;this.json=json;
    }
    public record Plan(String planNo,long varietyId,long siteId,String quantity,LocalDate startDate,LocalDate endDate){}
    public String create(String key,Plan body){
        if(body==null||body.planNo()==null||body.planNo().isBlank()||body.planNo().length()>64||body.varietyId()<=0||body.siteId()<=0||body.startDate()==null||body.endDate()==null||body.endDate().isBefore(body.startDate()))
            throw new IllegalArgumentException("INVALID_INPUT");
        var qty=SeedRules.quantity(body.quantity(),true);
        var actor=access.require("plan:write");
        String payload;
        try{payload=json.writeValueAsString(body);}catch(com.fasterxml.jackson.core.JsonProcessingException e){throw new IllegalArgumentException("INVALID_INPUT",e);}
        return idem.execute("plan:write",key,payload,()->access.require("plan:write"),()->{
            for(String table:new String[]{"seed_variety","seed_site"}){
                long id=table.equals("seed_variety")?body.varietyId():body.siteId();
                var row=jdbc.queryForMap("SELECT status FROM "+table+" WHERE tenant_id=? AND id=? FOR UPDATE",actor.tenantId(),id);
                if(!"ACTIVE".equals(row.get("status"))) throw new IllegalArgumentException("STATE_CONFLICT");
            }
            var holder=new GeneratedKeyHolder();
            jdbc.update(c->{var ps=c.prepareStatement("INSERT INTO seed_production_plan(tenant_id,dept_id,creator,plan_no,variety_id,site_id,planned_qty,unit,owner_id,start_date,end_date,status,revision) VALUES(?,?,?,?,?,?,?,'kg',?,?,?,'DRAFT',0)",Statement.RETURN_GENERATED_KEYS);
                Object[] args={actor.tenantId(),actor.deptId(),Long.toString(actor.userId()),body.planNo(),body.varietyId(),body.siteId(),qty,actor.userId(),java.sql.Date.valueOf(body.startDate()),java.sql.Date.valueOf(body.endDate())};
                for(int i=0;i<args.length;i++)ps.setObject(i+1,args[i]);return ps;},holder);
            long id=Objects.requireNonNull(holder.getKey()).longValue();
            workflow.history("plan:write",actor.deptId(),"plan",id,"create",null,"DRAFT",null);
            return Long.toString(id);
        });
    }
}
