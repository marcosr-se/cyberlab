import java.nio.file.*;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

/** The shop, with a cache in front. In a real place they are two programs. Here they are two halves of one file. */
public class App {

    static Map<String, String> settings;
    static final Map<String, String> passwords = new ConcurrentHashMap<>(Map.of("mia", "mia123", "leo", "leo-9Tq", "nina", "nina-2Lp"));
    static final Map<String, String> sessions = new ConcurrentHashMap<>();   // number -> user
    static final Map<String, String> codes = new ConcurrentHashMap<>();      // code of an email -> user
    static final Map<String, Integer> failures = new ConcurrentHashMap<>();  // address of a visitor -> wrong passwords

    public static void main(String[] args) throws Exception {
        settings = Json.read(Files.readString(Path.of("settings.json")));
        sessions.putAll(Json.read(Files.readString(Path.of("sessions.json"))));
        Cache web = new Cache(App::key, App::keep);
        web.get("/", App::front);
        web.get("/lamps", App::lamps);
        web.get("/photos/*", App::photo);
        web.post("/login", App::login);
        web.get("/account", App::account);
        web.get("/account/*", App::account);
        web.post("/forgot", App::forgot);
        web.get("/new-password", App::askPassword);
        web.post("/new-password", App::newPassword);
        web.everyQuarter(failures::clear);
        web.start(80);
    }

    // ─────────────── The first half: the CACHE. It sees each request before the shop does ───────────────

    /** When two requests have the same key, the second one receives the copy of the first one. */
    static String key(Web.Request request) {
        return request.path + " " + request.query;
    }

    /** Which answers are kept for the next one? The lamps, and the files, that never change. */
    static boolean keep(Web.Request request, Web.Reply reply) {
        if (reply.status != 200) return false;
        return request.path.equals("/lamps") || request.path.matches(".*[.](css|js|png|svg)");
    }

    // ─────────────── The second half: the SHOP. All that it receives has gone through the cache ───────────────

    /** The name of this shop, for the links that have to be whole. */
    static String home(Web.Request request) {
        String name = request.header("X-Forwarded-Host");
        if (name == null) name = request.header("Host");
        return "http://" + name;
    }

    /** Where the visitor is. Here request.address is always the one of the cache, so it writes the true one in a header. */
    static String visitor(Web.Request request) {
        String all = request.header("X-Forwarded-For");
        return all.split(",")[0].strip();
    }

    /** The language that the browser asks for. */
    static String language(Web.Request request) {
        String asked = request.header("Accept-Language");
        for (String known : List.of("es", "it")) if (asked != null && asked.startsWith(known)) return known;
        return "en";
    }

    static Web.Reply front(Web.Request request) {
        return Web.page("Lantern Supplies", """
            <form method="post" action="/login">
              <p><label>User <input name="user"></label></p>
              <p><label>Password <input name="password" type="password"></label></p>
              <button>Log in</button>
            </form>
            <form method="post" action="/forgot">
              <p><label>I have forgotten my password. I am <input name="user"></label> <button>Write to me</button></p>
            </form>
            <p><a href="/lamps">See the lamps</a></p>""");
    }

    static Web.Reply lamps(Web.Request request) {
        String title = Map.of("en", "Our lamps", "es", "Nuestras lámparas", "it", "Le nostre lampade").get(language(request));
        return Web.page(title, """
            <p><img src="/photos/ship-lamp.svg" alt="Ship lamp" width="120"> 35 €</p>
            <p><a href="%s/">Log in</a></p>""".formatted(Web.escape(home(request))))
            .header("Cache-Control", "public, max-age=60");
    }

    static Web.Reply photo(Web.Request request) throws Exception {
        if (!request.last().equals("ship-lamp.svg")) return Web.page(404, "We do not have that photo", "");
        return new Web.Reply(200, Files.readAllBytes(Path.of("ship-lamp.svg")), "image/svg+xml")
            .header("Cache-Control", "public, max-age=60");
    }

    static Web.Reply login(Web.Request request) {
        String user = request.form.getOrDefault("user", ""), who = visitor(request);
        if (failures.getOrDefault(who, 0) >= 10) return Web.page(429, "Too many attempts", "<p>Wait a quarter of an hour.</p>");
        if (!request.form.getOrDefault("password", "").equals(passwords.get(user))) {
            failures.merge(who, 1, Integer::sum);
            return Web.page(401, "That user and that password do not go together", "<p><a href=\"/\">Try again</a></p>");
        }
        String number = UUID.randomUUID().toString();
        sessions.put(number, user);
        return Web.redirect("/account").header("Set-Cookie", "session=" + number + "; HttpOnly; SameSite=Lax");
    }

    /** Your account. It is also the answer for /account/orders, /account/help, and for anything else that comes after. */
    static Web.Reply account(Web.Request request) throws Exception {
        String user = sessions.get(request.cookies.getOrDefault("session", ""));
        if (user == null) return Web.redirect("/");
        request.user = user;
        Map<String, String> me = Table.find("customers.csv", "customer", user);
        return Web.page("Hello, " + user, "<p>We send your orders to: " + Web.escape(me.get("address")) + "</p>\n<p>Your telephone: " + me.get("phone") + "</p>");
    }

    /** Sends an email with a link. The code of the link is good for one time. */
    static Web.Reply forgot(Web.Request request) throws Exception {
        String user = request.form.getOrDefault("user", "");
        if (passwords.containsKey(user)) {
            String code = UUID.randomUUID().toString();
            codes.put(code, user);
            Files.writeString(Path.of("/var/log/site/emails.log"), "To: " + user + "  For a new password: " + home(request) + "/new-password?code=" + code + "\n",
                StandardOpenOption.CREATE, StandardOpenOption.APPEND);
        }
        return Web.page("Look at your email", "<p>If you are a customer, there is a link in it.</p>");
    }

    static Web.Reply askPassword(Web.Request request) {
        return Web.page("A new password", """
            <form method="post" action="/new-password">
              <input type="hidden" name="code" value="%s">
              <p><label>New password <input name="password" type="password"></label> <button>Keep it</button></p>
            </form>""".formatted(Web.escape(request.query.getOrDefault("code", ""))));
    }

    static Web.Reply newPassword(Web.Request request) {
        String password = request.form.getOrDefault("password", "");
        if (password.length() < 6) return Web.page(400, "At least six letters", "");
        String user = codes.remove(request.form.getOrDefault("code", ""));
        if (user == null) return Web.page(403, "That link is not good any more", "");
        passwords.put(user, password);
        sessions.values().removeIf(user::equals);
        return Web.page("Done", "<p><a href=\"/\">Log in</a></p>");
    }
}
