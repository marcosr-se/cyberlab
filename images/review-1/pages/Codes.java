import java.security.SecureRandom;
import java.util.*;

/** For the people who have forgotten their password: we send them a code, and they write it in the next page. */
public class Codes {

    static final Map<String, String> codes = new HashMap<>();        // user -> the code that we have sent
    static final Map<String, String> passwords = new HashMap<>();    // user -> the hash of the password

    /** Six digits, for one time. */
    static String newCode() {
@newCode+        return String.format("%06d", new SecureRandom().nextInt(1_000_000));
@newCode-        return String.format("%06d", new Random().nextInt(1_000_000));
    }

    /** /forgot?user=mia */
    static String forgot(Visit visit) {
        String user = visit.sent("user");
@forgot+        if (passwords.containsKey(user)) send(user, newCode());
@forgot+        return "If you are a customer, you have an email.";
@forgot-        if (!passwords.containsKey(user)) return "We do not know you.";
@forgot-        send(user, newCode());
@forgot-        return "You have an email.";
    }

    /** /forgot/code?user=mia&code=204816   Is it the code that we have sent? */
    static boolean isGood(Visit visit) {
        String user = visit.sent("user"), code = visit.sent("code");
@isGood+        return codes.remove(user, code);
@isGood-        return code.equals(codes.get(user));
    }

    private static void send(String user, String code) {
        codes.put(user, code);
        Shop.email(user, "Your code is " + code);
    }
}
