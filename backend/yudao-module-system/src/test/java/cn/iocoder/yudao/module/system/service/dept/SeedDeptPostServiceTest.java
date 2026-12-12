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
}
