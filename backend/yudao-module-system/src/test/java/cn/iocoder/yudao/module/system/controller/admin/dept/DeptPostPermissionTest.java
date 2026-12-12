package cn.iocoder.yudao.module.system.controller.admin.dept;

import cn.iocoder.yudao.framework.common.biz.system.permission.dto.DeptDataPermissionRespDTO;
import cn.iocoder.yudao.framework.common.exception.ServiceException;
import cn.iocoder.yudao.framework.security.core.LoginUser;
import cn.iocoder.yudao.framework.security.core.util.SecurityFrameworkUtils;
import cn.iocoder.yudao.module.system.service.dept.SeedDeptPostService;
import cn.iocoder.yudao.module.system.service.permission.PermissionService;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.test.util.ReflectionTestUtils;

import java.util.List;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.Mockito.*;

class DeptPostPermissionTest {
    private final DeptController controller = new DeptController();
    private final PermissionService permissionService = mock(PermissionService.class);
    private final SeedDeptPostService posts = mock(SeedDeptPostService.class);

    @BeforeEach
    void setUp() {
        ReflectionTestUtils.setField(controller, "permissionService", permissionService);
        ReflectionTestUtils.setField(controller, "seedDeptPostService", posts);
        SecurityFrameworkUtils.setLoginUser(new LoginUser().setId(20L), new MockHttpServletRequest());
    }

    @AfterEach
    void cleanUp() {
        SecurityContextHolder.clearContext();
    }

    @Test
    void queriesPostsInsideDelegatedDepartment() {
        when(permissionService.getDeptDataPermission(20L))
                .thenReturn(new DeptDataPermissionRespDTO().setDeptIds(Set.of(8L)));
        when(posts.getPostIds(8L)).thenReturn(List.of(3L));
        assertEquals(List.of(3L), controller.getDeptPostIds(8L).getData());
    }

    @Test
    void deniesOtherDepartmentsBeforeQuery() {
        when(permissionService.getDeptDataPermission(20L))
                .thenReturn(new DeptDataPermissionRespDTO().setDeptIds(Set.of(8L)));
        assertThrows(ServiceException.class, () -> controller.getDeptPostIds(9L));
        verifyNoInteractions(posts);
    }
}
