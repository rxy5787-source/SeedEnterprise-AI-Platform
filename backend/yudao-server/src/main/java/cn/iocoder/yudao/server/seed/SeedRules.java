package cn.iocoder.yudao.server.seed;

import java.math.BigDecimal;
import java.util.Map;

public final class SeedRules {
    private SeedRules() {}
    private static final Map<String,String> TRANSITIONS = Map.ofEntries(
        Map.entry("plan:DRAFT:submit","PENDING_REVIEW"),
        Map.entry("plan:RETURNED:submit","PENDING_REVIEW"),
        Map.entry("plan:PENDING_REVIEW:approve","APPROVED"),
        Map.entry("plan:PENDING_REVIEW:return","RETURNED"),
        Map.entry("plan:APPROVED:complete_harvest","COMPLETED"),
        Map.entry("variety:DRAFT:activate","ACTIVE"),
        Map.entry("variety:ACTIVE:disable","DISABLED"),
        Map.entry("report:PENDING_REVIEW:return","RETURNED"),
        Map.entry("report:PENDING_REVIEW:reject","REJECTED"),
        Map.entry("report:PENDING_REVIEW:approve","APPROVED"),
        Map.entry("exception:OPEN:handle","HANDLED"),
        Map.entry("exception:HANDLED:retest","CLOSED"),
        Map.entry("exception:HANDLED:terminate","CLOSED"),
        Map.entry("task:OPEN:claim","CLAIMED"),
        Map.entry("task:CLAIMED:finish","DONE"),
        Map.entry("task:CLAIMED:transfer","OPEN")
    );
    public static String transition(String object, String state, String action) {
        String next = TRANSITIONS.get(object + ":" + state + ":" + action);
        if (next == null) throw new IllegalArgumentException("STATE_CONFLICT");
        return next;
    }
    public static BigDecimal quantity(String value, boolean positive) {
        if (value == null || !value.matches("[0-9]{1,15}(\\.[0-9]{1,3})?"))
            throw new IllegalArgumentException("INVALID_INPUT");
        BigDecimal n = new BigDecimal(value);
        if (positive && n.signum() == 0) throw new IllegalArgumentException("INVALID_INPUT");
        return n.setScale(3);
    }
    public static BigDecimal remaining(String available, String requested) {
        BigDecimal result = quantity(available,false).subtract(quantity(requested,true));
        if (result.signum() < 0) throw new IllegalArgumentException("QUANTITY_EXCEEDED");
        return result;
    }
    public static void processing(String input, String output, String loss, String reason) {
        BigDecimal i = quantity(input,true), o = quantity(output,false), l = quantity(loss,false);
        if (i.compareTo(o.add(l)) != 0 || (l.signum() > 0 && (reason == null || reason.isBlank())))
            throw new IllegalArgumentException("INVALID_INPUT");
    }
    public static void independentReview(long submitter, long reviewer) {
        if (submitter <= 0 || reviewer <= 0 || submitter == reviewer)
            throw new IllegalArgumentException("FORBIDDEN");
    }
    public static void version(int actual, int expected) {
        if (actual < 0 || actual != expected) throw new IllegalArgumentException("VERSION_CONFLICT");
    }
    public static void qualityDecision(boolean passed, String decision) {
        if (!("return".equals(decision) || (passed && "approve".equals(decision)) || (!passed && "reject".equals(decision))))
            throw new IllegalArgumentException("STANDARD_INVALID");
    }
}
