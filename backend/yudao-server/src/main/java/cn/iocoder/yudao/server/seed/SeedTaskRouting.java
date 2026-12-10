package cn.iocoder.yudao.server.seed;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import java.util.List;

@Component
public class SeedTaskRouting {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    public SeedTaskRouting(JdbcTemplate jdbc, SeedAccess access) {
        this.jdbc=jdbc;
        this.access=access;
    }
    // Explicit department selected by authorized business service; never trust a browser tenant ID.
    // Fail closed if no eligible employee exists; caller must roll back or record a dispatch exception.
    public long resolve(String initiatingPermission, long departmentId, String role, String action) {
        var actor=access.require(initiatingPermission);
        if(departmentId<=0 || role==null || action==null)
            throw new IllegalArgumentException("INVALID_INPUT");
        Integer allowed=jdbc.queryForObject("""
            SELECT COUNT(*) FROM seed_department_route
            WHERE tenant_id=? AND source_dept_id=? AND initiating_action=?
              AND target_action=? AND target_dept_id=? AND enabled=1
            """,Integer.class,actor.tenantId(),actor.deptId(),initiatingPermission,action,departmentId);
        if(allowed==null||allowed!=1) throw new IllegalArgumentException("TASK_ROUTE_UNAVAILABLE");
        List<Long> candidates=jdbc.queryForList("""
            SELECT DISTINCT u.id FROM system_users u
            JOIN system_user_role ur ON ur.user_id=u.id AND ur.tenant_id=u.tenant_id
            JOIN system_role r ON r.id=ur.role_id AND r.tenant_id=u.tenant_id
            JOIN system_dept d ON d.id=u.dept_id AND d.tenant_id=u.tenant_id
            WHERE u.tenant_id=? AND u.dept_id=? AND u.status=0 AND u.deleted=0
              AND ur.deleted=0 AND r.deleted=0 AND r.status=0 AND r.code=?
              AND d.deleted=0 AND d.status=0
            ORDER BY u.id
            """,Long.class,actor.tenantId(),departmentId,role);
        if(candidates.stream().noneMatch(id->access.eligible(id,actor.tenantId(),departmentId,role,action)))
            throw new IllegalArgumentException("TASK_ROUTE_UNAVAILABLE");
        return departmentId;
    }
}
