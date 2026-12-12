package cn.iocoder.yudao.module.system.service.dept;

import cn.iocoder.yudao.framework.tenant.core.context.TenantContextHolder;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.util.ReflectionTestUtils;
import java.util.List;
import java.util.Set;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;
import static org.mockito.ArgumentMatchers.*;

class SeedDeptPostServiceTest {
    @Test
    void rejectsMissingDepartmentBeforeMutation() {
        JdbcTemplate jdbc = mock(JdbcTemplate.class);
        SeedDeptPostService service = new SeedDeptPostService();
        ReflectionTestUtils.setField(service, "jdbc", jdbc);
        TenantContextHolder.setTenantId(1L);
        try {
            when(jdbc.queryForList(anyString(), eq(Long.class), eq(1L), eq(9L))).thenReturn(List.of());
            assertThrows(RuntimeException.class, () -> service.replace(9L, Set.of(2L)));
            verify(jdbc, never()).update(anyString(), any(Object[].class));
        } finally { TenantContextHolder.clear(); }
    }

    @Test
    void rejectsInvalidPostBeforeDeletingExistingMappings() {
        JdbcTemplate jdbc = mock(JdbcTemplate.class);
        SeedDeptPostService service = new SeedDeptPostService();
        ReflectionTestUtils.setField(service, "jdbc", jdbc);
        TenantContextHolder.setTenantId(1L);
        try {
            when(jdbc.queryForList(anyString(), eq(Long.class), eq(1L), eq(9L))).thenReturn(List.of(9L));
            when(jdbc.queryForList(anyString(), eq(Long.class), eq(1L), eq(2L))).thenReturn(List.of());
            assertThrows(RuntimeException.class, () -> service.replace(9L, Set.of(2L)));
            verify(jdbc, never()).update(anyString(), any(Object[].class));
        } finally { TenantContextHolder.clear(); }
    }

    @Test
    void replacesMappingsOnlyForCurrentTenant() {
        JdbcTemplate jdbc = mock(JdbcTemplate.class);
        SeedDeptPostService service = new SeedDeptPostService();
        ReflectionTestUtils.setField(service, "jdbc", jdbc);
        TenantContextHolder.setTenantId(7L);
        try {
            when(jdbc.queryForList(anyString(), eq(Long.class), eq(7L), eq(9L))).thenReturn(List.of(9L));
            when(jdbc.queryForList(anyString(), eq(Long.class), eq(7L), eq(2L))).thenReturn(List.of(2L));
            service.replace(9L, Set.of(2L));
            verify(jdbc).update("DELETE FROM seed_dept_post WHERE tenant_id=? AND dept_id=?", 7L, 9L);
            verify(jdbc).update("INSERT INTO seed_dept_post(tenant_id,dept_id,post_id) VALUES(?,?,?)", 7L, 9L, 2L);
        } finally { TenantContextHolder.clear(); }
    }

    @Test
    void rejectsDepartmentOutsideCurrentTenant() {
        JdbcTemplate jdbc = mock(JdbcTemplate.class);
        SeedDeptPostService service = new SeedDeptPostService();
        ReflectionTestUtils.setField(service, "jdbc", jdbc);
        TenantContextHolder.setTenantId(7L);
        try {
            when(jdbc.queryForList(anyString(), eq(Long.class), eq(7L), eq(9L))).thenReturn(List.of());
            assertThrows(RuntimeException.class, () -> service.getPostIds(9L));
            verify(jdbc).queryForList("SELECT id FROM system_dept WHERE tenant_id=? AND id=? AND deleted=0 AND status=0 FOR UPDATE", Long.class, 7L, 9L);
            verifyNoMoreInteractions(jdbc);
        } finally { TenantContextHolder.clear(); }
    }

    @Test
    void validatesOnlyPostsMappedToDepartment() {
        JdbcTemplate jdbc = mock(JdbcTemplate.class);
        SeedDeptPostService service = new SeedDeptPostService();
        ReflectionTestUtils.setField(service, "jdbc", jdbc);
        TenantContextHolder.setTenantId(7L);
        try {
            when(jdbc.queryForList(startsWith("SELECT id FROM system_dept"), eq(Long.class), eq(7L), eq(9L))).thenReturn(List.of(9L));
            when(jdbc.queryForList(startsWith("SELECT m.post_id"), eq(Long.class), eq(7L), eq(9L))).thenReturn(List.of(2L));
            assertDoesNotThrow(() -> service.validateAssignment(9L, Set.of(2L)));
            assertThrows(cn.iocoder.yudao.framework.common.exception.ServiceException.class,
                    () -> service.validateAssignment(9L, Set.of(3L)));
        } finally { TenantContextHolder.clear(); }
    }

    @Test
    void allowsNoPostsButRejectsPostsWithoutDepartment() {
        SeedDeptPostService service = new SeedDeptPostService();
        assertDoesNotThrow(() -> service.validateAssignment(null, Set.of()));
        assertThrows(cn.iocoder.yudao.framework.common.exception.ServiceException.class,
                () -> service.validateAssignment(null, Set.of(2L)));
    }

    @Test
    void queryReturnsOnlyEnabledPostsFromCurrentTenant() {
        var datasource = new org.springframework.jdbc.datasource.DriverManagerDataSource(
                "jdbc:h2:mem:dept_post_query;DB_CLOSE_DELAY=-1", "sa", "");
        JdbcTemplate jdbc = new JdbcTemplate(datasource);
        jdbc.execute("CREATE TABLE system_dept (id BIGINT, tenant_id BIGINT, deleted INT, status INT)");
        jdbc.execute("CREATE TABLE system_post (id BIGINT, tenant_id BIGINT, deleted INT, status INT)");
        jdbc.execute("CREATE TABLE seed_dept_post (tenant_id BIGINT, dept_id BIGINT, post_id BIGINT)");
        jdbc.update("INSERT INTO system_dept VALUES (9, 7, 0, 0), (19, 8, 0, 0)");
        jdbc.update("INSERT INTO system_post VALUES (2, 7, 0, 0), (3, 7, 0, 1), (4, 7, 1, 0), (2, 8, 0, 0), (5, 8, 0, 0)");
        jdbc.update("INSERT INTO seed_dept_post VALUES (7, 9, 2), (7, 9, 3), (7, 9, 4), (7, 9, 5), (8, 19, 5)");
        SeedDeptPostService service = new SeedDeptPostService();
        ReflectionTestUtils.setField(service, "jdbc", jdbc);
        try {
            TenantContextHolder.setTenantId(7L);
            assertEquals(List.of(2L), service.getPostIds(9L));
            assertThrows(cn.iocoder.yudao.framework.common.exception.ServiceException.class, () -> service.getPostIds(19L));
            TenantContextHolder.setTenantId(8L);
            assertEquals(List.of(5L), service.getPostIds(19L));
            assertThrows(cn.iocoder.yudao.framework.common.exception.ServiceException.class, () -> service.getPostIds(9L));
        } finally {
            TenantContextHolder.clear();
        }
    }

    @Test
    void caughtValidationErrorDoesNotRollbackOuterTransaction() {
        org.springframework.jdbc.datasource.DriverManagerDataSource ds =
                new org.springframework.jdbc.datasource.DriverManagerDataSource(
                        "jdbc:h2:mem:seed_assignment_tx;DB_CLOSE_DELAY=-1", "sa", "");
        JdbcTemplate jdbc = new JdbcTemplate(ds);
        jdbc.execute("CREATE TABLE IF NOT EXISTS seed_import_probe (id BIGINT PRIMARY KEY)");
        jdbc.update("DELETE FROM seed_import_probe");
        var manager = new org.springframework.jdbc.datasource.DataSourceTransactionManager(ds);
        var target = new SeedDeptPostService();
        var interceptor = new org.springframework.transaction.interceptor.TransactionInterceptor(
                manager, new org.springframework.transaction.annotation.AnnotationTransactionAttributeSource());
        var factory = new org.springframework.aop.framework.ProxyFactory(target);
        factory.setProxyTargetClass(true);
        factory.addAdvice(interceptor);
        var service = (SeedDeptPostService) factory.getProxy();
        var transaction = new org.springframework.transaction.support.TransactionTemplate(manager);
        transaction.executeWithoutResult(status -> {
            jdbc.update("INSERT INTO seed_import_probe VALUES (1)");
            assertThrows(cn.iocoder.yudao.framework.common.exception.ServiceException.class,
                    () -> service.validateAssignment(null, Set.of(2L)));
            assertFalse(status.isRollbackOnly());
            jdbc.update("INSERT INTO seed_import_probe VALUES (2)");
        });
        assertEquals(2, jdbc.queryForObject("SELECT COUNT(*) FROM seed_import_probe", Integer.class));
    }
}
