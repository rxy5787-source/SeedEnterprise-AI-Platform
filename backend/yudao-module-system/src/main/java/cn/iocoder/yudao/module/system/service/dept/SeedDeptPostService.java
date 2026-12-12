package cn.iocoder.yudao.module.system.service.dept;

import cn.iocoder.yudao.framework.tenant.core.context.TenantContextHolder;
import jakarta.annotation.Resource;
import cn.iocoder.yudao.framework.common.exception.ServiceException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.Set;
import static cn.iocoder.yudao.framework.common.exception.util.ServiceExceptionUtil.exception;
import static cn.iocoder.yudao.framework.common.exception.enums.GlobalErrorCodeConstants.BAD_REQUEST;

@Service
public class SeedDeptPostService {
    @Resource private JdbcTemplate jdbc;

    private Long tenant() {
        return TenantContextHolder.getRequiredTenantId();
    }

    private void requireDepartment(Long tenant, Long deptId) {
        List<Long> rows = jdbc.queryForList(
                "SELECT id FROM system_dept WHERE tenant_id=? AND id=? AND deleted=0 AND status=0 FOR UPDATE",
                Long.class, tenant, deptId);
        if (rows.isEmpty()) throw exception(BAD_REQUEST);
    }

    @Transactional
    public List<Long> getPostIds(Long deptId) {
        Long tenant = tenant();
        requireDepartment(tenant, deptId);
        return jdbc.queryForList(
                "SELECT m.post_id FROM seed_dept_post m JOIN system_post p ON p.id=m.post_id AND p.tenant_id=m.tenant_id WHERE m.tenant_id=? AND m.dept_id=? AND p.deleted=0 AND p.status=0 ORDER BY m.post_id",
                Long.class, tenant, deptId);
    }

    @Transactional
    public void replace(Long deptId, Set<Long> postIds) {
        Long tenant = tenant();
        requireDepartment(tenant, deptId);
        if (postIds == null || postIds.size() > 100 || postIds.stream().anyMatch(id -> id == null || id <= 0))
            throw exception(BAD_REQUEST);
        for (Long postId : postIds.stream().sorted().toList()) {
            if (jdbc.queryForList("SELECT id FROM system_post WHERE tenant_id=? AND id=? AND deleted=0 AND status=0 FOR UPDATE",
                    Long.class, tenant, postId).isEmpty()) throw exception(BAD_REQUEST);
        }
        jdbc.update("DELETE FROM seed_dept_post WHERE tenant_id=? AND dept_id=?", tenant, deptId);
        for (Long postId : postIds)
            jdbc.update("INSERT INTO seed_dept_post(tenant_id,dept_id,post_id) VALUES(?,?,?)", tenant, deptId, postId);
    }

    /** Validate newly assigned posts, retaining unchanged legacy assignments. */
    @Transactional(noRollbackFor = ServiceException.class)
    public void validateAssignment(Long deptId, Set<Long> postIds) {
        if (postIds == null || postIds.isEmpty()) return;
        if (deptId == null) throw exception(BAD_REQUEST);
        if (!getPostIds(deptId).containsAll(postIds)) throw exception(BAD_REQUEST);
    }
}
