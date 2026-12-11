package cn.iocoder.yudao.server.seed;
import cn.iocoder.yudao.framework.common.exception.ServiceException;
import java.util.Map;
import java.util.function.Supplier;

/** Translate only known domain failures at the seed API boundary. */
public final class SeedErrors {
    private SeedErrors() {}
    private record Error(int code,String message) {}
    private static final Map<String,Error> ERRORS=Map.ofEntries(
        Map.entry("INVALID_INPUT",new Error(400,"业务参数不合法")),
        Map.entry("TASK_ROUTE_UNAVAILABLE",new Error(409,"未配置有效部门流转规则或无合格接收员工")),
        Map.entry("STATE_CONFLICT",new Error(409,"业务状态已变化，请刷新")),
        Map.entry("VERSION_CONFLICT",new Error(409,"单据版本已变化，请刷新")),
        Map.entry("TASK_CONFLICT",new Error(409,"任务状态已变化，请刷新")),
        Map.entry("QUANTITY_EXCEEDED",new Error(400,"数量超过可用余额")),
        Map.entry("FORBIDDEN",new Error(403,"无权执行该业务操作")),
        Map.entry("STANDARD_INVALID",new Error(400,"检测结果不允许该操作")),
        Map.entry("IDEMPOTENCY_CONFLICT",new Error(409,"请求编号已用于其他操作"))
    );
    public static <T> T invoke(Supplier<T> operation) {
        try { return operation.get(); }
        catch(IllegalArgumentException e) {
            Error error=e.getMessage()==null?null:ERRORS.get(e.getMessage());
            if(error==null) throw e;
            throw new ServiceException(error.code(),error.message());
        }
        catch(org.springframework.dao.EmptyResultDataAccessException e) {
            throw new ServiceException(404,"业务单据不存在或不可访问");
        }
    }
}
