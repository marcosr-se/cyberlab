import java.nio.ByteBuffer;
import java.time.Instant;
import java.util.*;
import java.util.concurrent.*;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

/** The front door of Lantern Supplies: a password, and a code of the telephone for those who want it. */
public class App {

    // Hash Day says how to keep passwords. Here they are as they are, so that you can read the rest better.
    static final Map<String, String> passwords = Map.of("mia", "mia123", "leo", "leo-9Tq", "sara", "sara-4Kd", "tom", "tom-7Wz");
    /** The secret that the shop and the telephone of that person share. Only Mia has the second step for now. */
    static final Map<String, String> secrets = Map.of("mia", "the-shop-and-the-phone-of-mia");

    static final Map<String, String> sessions = new ConcurrentHashMap<>();    // session number -> user
    static final Map<String, Integer> failures = new ConcurrentHashMap<>();   // user -> how many times it has gone wrong
    static final int LIMIT = 3;

    public static void main(String[] args) throws Exception {
        if (args.length == 2) { System.out.println(code(secrets.get(args[1]), Instant.now())); return; }   // the telephone
        Web web = new Web();
        web.get("/", App::home);
        web.post("/login", App::login);
        web.get("/code", App::askCode);
        web.post("/code", App::checkCode);
        web.get("/account", App::account);
        web.start(80);
    }

    static Web.Reply home(Web.Request request) {
        return Web.page("Lantern Supplies", """
            <form method="post" action="/login">
              <p><label>User <input name="user"></label></p>
              <p><label>Password <input name="password" type="password"></label></p>
              <button>Log in</button>
            </form>""");
    }

    static Web.Reply login(Web.Request request) {
        String user = request.form.getOrDefault("user", ""), password = request.form.getOrDefault("password", "");

        if (failures.getOrDefault(user, 0) >= LIMIT) return Web.page(429, "This account is locked", "<p>Call the shop, from ten to eight.</p>");

        if (!password.equals(passwords.get(user))) {
            failures.merge(user, 1, Integer::sum);
            return Web.page(401, "That user and that password do not go together", "<p><a href=\"/\">Try again</a></p>");
        }
        failures.remove(user);

        String number = UUID.randomUUID().toString();
        sessions.put(number, user);
        return Web.redirect(secrets.containsKey(user) ? "/code" : "/account").header("Set-Cookie", "session=" + number + "; HttpOnly; SameSite=Lax");
    }

    /** The second step, only for the people who have a secret. */
    static Web.Reply askCode(Web.Request request) {
        return Web.page("The code of your telephone", """
            <form method="post" action="/code">
              <p><label>Six digits <input name="code"></label> <button>Go in</button></p>
            </form>""");
    }

    static Web.Reply checkCode(Web.Request request) {
        String number = request.cookies.getOrDefault("session", "");
        String user = sessions.get(number);
        if (user == null) return Web.redirect("/");
        if (!goodCode(user, request.form.getOrDefault("code", ""))) return Web.page(401, "That is not the code", "<p><a href=\"/code\">Try again</a></p>");
        return Web.redirect("/account");
    }

    static Web.Reply account(Web.Request request) {
        String user = sessions.get(request.cookies.getOrDefault("session", ""));
        if (user == null) return Web.redirect("/");
        request.user = user;
        return Web.page("Hello, " + user, "<p>Your address, your orders and your card are here.</p>");
    }

    /** Runs something every fifteen minutes. */
    static void everyQuarter(Runnable task) {
        ScheduledExecutorService clock = Executors.newSingleThreadScheduledExecutor(r -> { Thread t = new Thread(r); t.setDaemon(true); return t; });
        clock.scheduleAtFixedRate(task, 15, 15, TimeUnit.MINUTES);
    }

    /** The code of now, or the one of half a minute ago: people are slow. */
    static boolean goodCode(String user, String code) {
        Instant now = Instant.now();
        String secret = secrets.get(user);
        return secret != null && (code.equals(code(secret, now)) || code.equals(code(secret, now.minusSeconds(30))));
    }

    /** Six digits that change every thirty seconds. The telephone does the same sum. (It is a standard: TOTP, RFC 6238.) */
    static String code(String secret, Instant when) {
        try {
            Mac mac = Mac.getInstance("HmacSHA1");
            mac.init(new SecretKeySpec(secret.getBytes(), "HmacSHA1"));
            byte[] hash = mac.doFinal(ByteBuffer.allocate(8).putLong(when.getEpochSecond() / 30).array());
            int number = ByteBuffer.wrap(hash, hash[19] & 15, 4).getInt() & 0x7fffffff;
            return "%06d".formatted(number % 1_000_000);
        } catch (java.security.GeneralSecurityException e) { throw new IllegalStateException(e); }
    }
}
