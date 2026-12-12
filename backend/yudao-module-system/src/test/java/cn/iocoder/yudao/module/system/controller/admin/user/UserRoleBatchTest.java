package cn.iocoder.yudao.module.system.controller.admin.user;

import cn.iocoder.yudao.module.system.dal.dataobject.permission.UserRoleDO;
import cn.iocoder.yudao.module.system.dal.dataobject.user.AdminUserDO;
import cn.iocoder.yudao.module.system.dal.mysql.permission.UserRoleMapper;
import cn.iocoder.yudao.module.system.service.user.AdminUserService;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;
import java.util.List;
import java.util.Map;
import java.util.Set;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class UserRoleBatchTest {
    private final AdminUserService users = mock(AdminUserService.class);
    private final UserRoleMapper roles = mock(UserRoleMapper.class);
    private final UserController controller = new UserController();

    UserRoleBatchTest() {
        ReflectionTestUtils.setField(controller, "userService", users);
        ReflectionTestUtils.setField(controller, "userRoleMapper", roles);
    }

    @Test
    void mapsVisibleUsersAndDistinguishesUnassignedFromInvisible() {
        List<Long> requested = List.of(1L, 2L, 3L);
        AdminUserDO first = new AdminUserDO();
        first.setId(1L);
        AdminUserDO second = new AdminUserDO();
        second.setId(2L);
        when(users.getUserList(requested)).thenReturn(List.of(first, second));
        UserRoleDO role = new UserRoleDO();
        role.setUserId(1L);
        role.setRoleId(9L);
        when(roles.selectList(any(LambdaQueryWrapper.class))).thenReturn(List.of(role));
        assertEquals(Map.of(1L, Set.of(9L), 2L, Set.of()),
                controller.getVisibleUserRoleIds(requested).getData());
        verify(roles, times(1)).selectList(any(LambdaQueryWrapper.class));
    }

    @Test
    void emptyVisibleScopeDoesNotQueryRoleTable() {
        List<Long> requested = List.of(99L);
        when(users.getUserList(requested)).thenReturn(List.of());
        assertTrue(controller.getVisibleUserRoleIds(requested).getData().isEmpty());
        verifyNoInteractions(roles);
    }
}
