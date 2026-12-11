package cn.iocoder.yudao.server.seed;
import org.springframework.stereotype.Service;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.dao.EmptyResultDataAccessException;
import org.springframework.security.access.AccessDeniedException;
import java.util.*;

@Service
public class SeedTraceService {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    private final SeedBusinessQueryService query;
    public SeedTraceService(JdbcTemplate jdbc,SeedAccess access,SeedBusinessQueryService query){
        this.jdbc=jdbc;this.access=access;this.query=query;
    }
    public record Node(String resource,String id,Map<String,Object> data){}
    public record Edge(String fromResource,String fromId,String toResource,String toId,String relation){}
    public record Trace(List<Node> nodes,List<Edge> edges,boolean limited){}
    private static final int LIMIT=100;
    private final class Graph {
        final Map<String,Node> nodes=new LinkedHashMap<>();
        final Set<Edge> edges=new LinkedHashSet<>();
        boolean limited=false;
        boolean add(String resource,long id){
            String key=resource+":"+id;
            if(nodes.containsKey(key))return true;
            if(nodes.size()>=LIMIT){limited=true;return false;}
            try{
                var data=query.detail(resource,id);
                nodes.put(key,new Node(resource,Long.toString(id),data));
                return true;
            }catch(AccessDeniedException|EmptyResultDataAccessException e){return false;}
        }
        void link(String from,long f,String to,long t,String relation){
            if(add(from,f)&&add(to,t))edges.add(new Edge(from,Long.toString(f),to,Long.toString(t),relation));
        }
    }
    public List<String> types(){
        var a=access.current();
        var types=new ArrayList<String>();
        if(access.allows(a,"demo:read")||access.allows(a,"harvest:complete")||access.allows(a,"processing:complete"))types.add("production");
        if(access.allows(a,"demo:read")||access.allows(a,"processing:complete")||access.allows(a,"report:submit"))types.add("processing");
        return List.copyOf(types);
    }
    public Trace trace(String type,long id){
        if(id<=0||!Set.of("production","processing").contains(type))throw new IllegalArgumentException("INVALID_INPUT");
        var a=access.current();
        String root="production".equals(type)?"production-batches":"processing-batches";
        // Root must be independently visible before following any relations.
        query.detail(root,id);
        Graph g=new Graph();g.add(root,id);
        if("production".equals(type)) production(g,a.tenantId(),id,true);
        else processing(g,a.tenantId(),id,true);
        return new Trace(List.copyOf(g.nodes.values()),List.copyOf(g.edges),g.limited);
    }
    private List<Long> ids(Graph g,String sql,Object... args){
        var rows=jdbc.queryForList(sql+" LIMIT 101",Long.class,args);
        if(rows.size()>LIMIT)g.limited=true;
        return rows.stream().limit(LIMIT).toList();
    }
    private void production(Graph g,long tenant,long id,boolean downstream){
        if(!g.add("production-batches",id))return;
        Long plan=jdbc.queryForObject("SELECT plan_id FROM seed_production_batch WHERE tenant_id=? AND id=?",Long.class,tenant,id);
        if(plan!=null)g.link("plans",plan,"production-batches",id,"harvest");
        if(downstream)for(long p:ids(g,"SELECT processing_batch_id FROM seed_batch_relation WHERE tenant_id=? AND production_batch_id=? ORDER BY id",tenant,id)){
            g.link("production-batches",id,"processing-batches",p,"processing");
            processing(g,tenant,p,false);
        }
    }
    private void processing(Graph g,long tenant,long id,boolean upstream){
        if(!g.add("processing-batches",id))return;
        if(upstream)for(long p:ids(g,"SELECT production_batch_id FROM seed_batch_relation WHERE tenant_id=? AND processing_batch_id=? ORDER BY id",tenant,id)){
            g.link("production-batches",p,"processing-batches",id,"processing");
            production(g,tenant,p,false);
        }
        for(long r:ids(g,"SELECT id FROM seed_quality_report WHERE tenant_id=? AND batch_id=? ORDER BY revision",tenant,id)){
            g.link("processing-batches",id,"reports",r,"inspection");
            if(!g.add("reports",r))continue;
            for(long e:ids(g,"SELECT id FROM seed_quality_exception WHERE tenant_id=? AND report_id=? ORDER BY id",tenant,r))
                g.link("reports",r,"exceptions",e,"exception");
            for(long rel:ids(g,"SELECT id FROM seed_quality_release WHERE tenant_id=? AND report_id=? ORDER BY id",tenant,r)){
                g.link("reports",r,"releases",rel,"release");
                if(!g.add("releases",rel))continue;
                for(long receipt:ids(g,"SELECT id FROM seed_receipt WHERE tenant_id=? AND release_id=? ORDER BY id",tenant,rel)){
                    g.link("releases",rel,"receipts",receipt,"receipt");
                    if(!g.add("receipts",receipt))continue;
                    for(long lot:ids(g,"SELECT lot_id FROM seed_stock_transaction WHERE tenant_id=? AND source_type='receipt' AND source_id=? ORDER BY id",tenant,receipt))
                        g.link("receipts",receipt,"inventory",lot,"stock");
                }
            }
        }
    }
}
