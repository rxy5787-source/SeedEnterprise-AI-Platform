package cn.iocoder.yudao.server.seed;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.HexFormat;
import java.util.Objects;
import java.util.function.Supplier;

@Component
public class SeedIdempotency {
    private final JdbcTemplate jdbc;
    private final SeedAccess access;
    private final TransactionTemplate tx;

    public SeedIdempotency(JdbcTemplate jdbc, SeedAccess access, PlatformTransactionManager manager) {
        this.jdbc = jdbc;
        this.access = access;
        this.tx = new TransactionTemplate(manager);
        this.tx.setPropagationBehavior(TransactionDefinition.PROPAGATION_REQUIRED);
    }

    // Callers supply canonical validated payload including target ID and versions.
    // Authorization callback must check object scope on both initial execution and replay.
    public String execute(String action, String key, String canonicalPayload,
                          Runnable authorizeObject, Supplier<String> mutation) {
        if (action == null || action.length() > 32 || key == null
                || !key.matches("[a-z0-9-]{1,128}") || canonicalPayload == null)
            throw new IllegalArgumentException("INVALID_INPUT");
        var actor = access.require(action);
        String hash = sha256(canonicalPayload);
        return tx.execute(status -> {
            jdbc.update("""
                INSERT INTO seed_idempotency
                (tenant_id,dept_id,creator,action,request_key,request_hash,actor_id,result_ref,created_at)
                VALUES (?,?,?,?,?,?,?,'',CURRENT_TIMESTAMP)
                ON DUPLICATE KEY UPDATE id=id
                """, actor.tenantId(),actor.deptId(),Long.toString(actor.userId()),
                action,key,hash,actor.userId());
            var row = jdbc.queryForMap("""
                SELECT actor_id,dept_id,request_hash,result_ref FROM seed_idempotency
                WHERE tenant_id=? AND action=? AND request_key=? FOR UPDATE
                """,actor.tenantId(),action,key);
            if (((Number) row.get("actor_id")).longValue() != actor.userId()
                    || !Objects.equals(hash,row.get("request_hash")))
                throw new IllegalArgumentException("IDEMPOTENCY_CONFLICT");
            access.requireOwnDepartment(actor,actor.tenantId(),((Number)row.get("dept_id")).longValue());
            var current=access.require(action);
            if(current.userId()!=actor.userId()||current.tenantId()!=actor.tenantId()||current.deptId()!=actor.deptId())
                throw new org.springframework.security.access.AccessDeniedException("Business identity changed");
            authorizeObject.run();
            String previous = (String) row.get("result_ref");
            if (!previous.isEmpty()) return previous;
            String result = mutation.get();
            if (result == null || result.isBlank() || result.length() > 255)
                throw new IllegalStateException("Invalid business result reference");
            int changed = jdbc.update("""
                UPDATE seed_idempotency SET result_ref=?
                WHERE tenant_id=? AND action=? AND request_key=? AND result_ref=''
                """,result,actor.tenantId(),action,key);
            if (changed != 1) throw new IllegalStateException("Idempotency update failed");
            return result;
        });
    }

    private static String sha256(String payload) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256")
                    .digest(payload.getBytes(StandardCharsets.UTF_8)));
        } catch (java.security.NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }
}
