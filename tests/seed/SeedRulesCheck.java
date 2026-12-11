import cn.iocoder.yudao.server.seed.SeedRules;
public class SeedRulesCheck {
    static int count;
    static void check(boolean ok) { if(!ok) throw new AssertionError("case "+count); count++; }
    static void reject(String code,Runnable action) {
        try { action.run(); } catch(IllegalArgumentException e) { check(code.equals(e.getMessage())); return; }
        throw new AssertionError("Expected "+code);
    }
    public static void main(String[] args) {
        check(SeedRules.transition("plan","DRAFT","submit").equals("PENDING_REVIEW"));
        check(SeedRules.transition("plan","RETURNED","submit").equals("PENDING_REVIEW"));
        reject("STATE_CONFLICT",()->SeedRules.transition("plan","DRAFT","approve"));
        check(SeedRules.quantity("0.001",true).toPlainString().equals("0.001"));
        for(String s:new String[]{"0","-1","1.0001","1e2","", "1000000000000000"})
            reject("INVALID_INPUT",()->SeedRules.quantity(s,true));
        check(SeedRules.remaining("75","50").toPlainString().equals("25.000"));
        reject("QUANTITY_EXCEEDED",()->SeedRules.remaining("25","26"));
        SeedRules.processing("80","75","5","loss"); count++;
        reject("INVALID_INPUT",()->SeedRules.processing("80","75","4","loss"));
        reject("INVALID_INPUT",()->SeedRules.processing("80","75","5",""));
        reject("FORBIDDEN",()->SeedRules.independentReview(1,1));
        reject("VERSION_CONFLICT",()->SeedRules.version(2,1));
        reject("STANDARD_INVALID",()->SeedRules.qualityDecision(false,"approve"));
        SeedRules.qualityDecision(false,"reject"); count++;
        System.out.println("SeedRules checks passed: "+count);
    }
}
