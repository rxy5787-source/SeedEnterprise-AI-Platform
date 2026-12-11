package cn.iocoder.yudao.server.seed;

import cn.iocoder.yudao.framework.datapermission.core.util.DataPermissionUtils;
import cn.iocoder.yudao.framework.security.core.util.SecurityFrameworkUtils;
import cn.iocoder.yudao.framework.tenant.core.context.TenantContextHolder;
import cn.iocoder.yudao.module.system.service.permission.PermissionService;
import cn.iocoder.yudao.module.system.service.user.AdminUserService;
import org.springframework.stereotype.Component;
import org.springframework.security.access.AccessDeniedException;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

@Component
public class SeedAccess {
    private final PermissionService permissions;
    private final AdminUserService users;
    private static final Map<String,Set<String>> ACTIONS = Map.of(
        "seed_rd_operator", Set.of("variety:write","variety:activate"),
        "seed_production_operator", Set.of("site:read","plan:write","plan:submit","harvest:complete"),
        "seed_production_reviewer", Set.of("plan:review","site:write"),
        "seed_processing_operator", Set.of("processing:complete"),
        "seed_quality_operator", Set.of("report:submit","exception:handle"),
        "seed_quality_reviewer", Set.of("report:review","exception:decide","standard:write","standard:activate"),
        "seed_warehouse_operator", Set.of("receipt:confirm","inventory:read"),
        "seed_warehouse_manager", Set.of("warehouse:write","inventory:read"),
        "seed_business_dispatcher", Set.of("task:assign","task:transfer"),
        "seed_demo_viewer", Set.of("demo:read")
    );
    public SeedAccess(PermissionService permissions, AdminUserService users) {
        this.permissions = permissions;
        this.users = users;
    }
    public record Actor(long tenantId, long userId, long deptId, Set<String> roles) {}
    public Actor current() {
        var login = SecurityFrameworkUtils.getLoginUser();
        Long tenant = TenantContextHolder.getTenantId();
        if (login == null || tenant == null || TenantContextHolder.isIgnore()
                || !Objects.equals(login.getUserType(), cn.iocoder.yudao.framework.common.enums.UserTypeEnum.ADMIN.getValue())
                || SecurityFrameworkUtils.skipPermissionCheck()
                || !Objects.equals(tenant, login.getTenantId()))
            throw denied();
        var user = users.getUser(login.getId());
        if (user == null || !Objects.equals(user.getStatus(), 0)
                || !Objects.equals(user.getTenantId(), tenant) || user.getDeptId() == null)
            throw denied();
        Set<String> roles = permissions.getEnableUserRoleListByUserIdFromCache(user.getId())
                .stream().map(r -> r.getCode()).filter(ACTIONS::containsKey)
                .collect(Collectors.toUnmodifiableSet());
        return new Actor(tenant, user.getId(), user.getDeptId(), roles);
    }
    public boolean allows(Actor actor, String action) {
        return actor.roles().stream().anyMatch(r -> ACTIONS.get(r).contains(action))
                && permissions.hasAnyPermissions(actor.userId(), "seed:" + action);
    }
    public boolean eligible(long userId,long tenantId,long deptId,String role,String action) {
        // An approved route may target another department. Only this internal candidate lookup
        // bypasses the caller's department filter; tenant, target department, role and action are checked below.
        var user=DataPermissionUtils.executeIgnore(() -> users.getUser(userId));
        return user!=null && Objects.equals(user.getTenantId(),tenantId)
            && Objects.equals(user.getDeptId(),deptId) && Objects.equals(user.getStatus(),0)
            && ACTIONS.getOrDefault(role,Set.of()).contains(action)
            && permissions.getEnableUserRoleListByUserIdFromCache(userId).stream().anyMatch(r->role.equals(r.getCode()))
            && permissions.hasAnyPermissions(userId,"seed:"+action);
    }
    public Actor require(String action) {
        Actor actor = current();
        if (actor.roles().stream().noneMatch(r -> ACTIONS.get(r).contains(action))
                || !permissions.hasAnyPermissions(actor.userId(), "seed:" + action))
            throw denied();
        return actor;
    }
    public void requireTenant(Actor actor, long tenantId) {
        if (actor.tenantId() != tenantId) throw denied();
    }
    public void requireOwnDepartment(Actor actor, long tenantId, long deptId) {
        requireTenant(actor, tenantId);
        if (actor.deptId() != deptId) throw denied();
    }
    public void requireClaimedTask(Actor actor, long tenantId, Long candidateDept,
                                   String candidateRole, Long assignee, String status) {
        requireTenant(actor, tenantId);
        if (!Objects.equals(candidateDept, actor.deptId()) || !actor.roles().contains(candidateRole)
                || !Objects.equals(assignee, actor.userId()) || !"CLAIMED".equals(status))
            throw denied();
    }
    private static AccessDeniedException denied() {
        return new AccessDeniedException("Seed business access denied");
    }
}
