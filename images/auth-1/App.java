import java.io.IOException;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

/** The door of Lantern Supplies: log in, log out, and get a new password when you have forgotten yours. */
public class App {

    // Hash Day says how to keep passwords. Here they are as they are, so that you can read the rest better.
    static final Map<String, String> passwords = new ConcurrentHashMap<>(Map.of("mia", "mia123", "leo", "leo-9Tq", "sara", "sara-4Kd", "tom", "tom-7Wz"));
    static final Map<String, String> sessions = new ConcurrentHashMap<>();   // session number -> user
    static final Map<String, String> codes = new ConcurrentHashMap<>();      // user -> the code that we have sent to them

    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.get("/", App::home);
        web.post("/login", App::login);
        web.get("/account", App::account);
        web.post("/logout", App::logout);
        web.get("/forgot", App::forgot);
        web.post("/forgot", App::sendCode);
        web.get("/new-password", App::newPassword);
        web.post("/new-password", App::changePassword);
        web.start(80);
    }

    static Web.Reply home(Web.Request request) {
        return Web.page("Lantern Supplies", """
            <form method="post" action="/login">
              <p><label>User <input name="user"></label></p>
              <p><label>Password <input name="password" type="password"></label></p>
              <button>Log in</button>
            </form>
            <p><a href="/forgot">I have forgotten my password</a></p>""");
    }

    static Web.Reply login(Web.Request request) {
        String user = request.form.getOrDefault("user", ""), password = request.form.getOrDefault("password", "");
        if (!passwords.containsKey(user)) return Web.page(401, "There is no customer with that name", "<p><a href=\"/\">Try again</a></p>");
        if (!passwords.get(user).equals(password)) return Web.page(401, "That is not the password", "<p><a href=\"/\">Try again</a></p>");
        String session = UUID.randomUUID().toString();
        sessions.put(session, user);
        return Web.redirect("/account").header("Set-Cookie", "session=" + session + "; HttpOnly; SameSite=Lax");
    }

    static Web.Reply account(Web.Request request) {
        String session = request.cookies.getOrDefault("session", "");
        String user = sessions.get(session);
        if (user == null) return Web.redirect("/");
        request.user = user;
        return Web.page("Hello, " + user, """
            <p>Your address, your orders and your card are here.</p>
            <form method="post" action="/logout"><button>Log out</button></form>""");
    }

    static Web.Reply logout(Web.Request request) {
        return Web.page("See you soon", "<p><a href=\"/\">Log in again</a></p>");
    }

    static Web.Reply forgot(Web.Request request) {
        return Web.page("A new password", """
            <form method="post" action="/forgot">
              <p><label>User <input name="user"></label> <button>Send me a code</button></p>
            </form>""");
    }

    /** Makes a code and sends it by email. */
    static Web.Reply sendCode(Web.Request request) throws IOException {
        String user = request.form.getOrDefault("user", "");
        if (!passwords.containsKey(user)) return Web.page(404, "There is no customer with that name", "<p><a href=\"/forgot\">Try again</a></p>");
        String code = String.format("%04d", new Random().nextInt(10_000));
        codes.put(user, code);
        email(user, "Your code is code=" + code + "  Write it in /new-password");
        return Web.page("Look at your email", "<p>We have sent you a code. <a href=\"/new-password\">Write it here</a>.</p>");
    }

    static Web.Reply newPassword(Web.Request request) {
        return Web.page("A new password", """
            <form method="post" action="/new-password">
              <p><label>User <input name="user"></label></p>
              <p><label>The code of the email <input name="code"></label></p>
              <p><label>New password <input name="password" type="password"></label></p>
              <button>Change it</button>
            </form>""");
    }

    /** Changes the password, if the code is the one that we sent. */
    static Web.Reply changePassword(Web.Request request) {
        String user = request.form.getOrDefault("user", ""), code = request.form.getOrDefault("code", ""), password = request.form.getOrDefault("password", "");
        if (password.length() < 4) return Web.page(400, "That password is too short", "<p><a href=\"/new-password\">Try again</a></p>");
        if (!code.equals(codes.get(user))) return Web.page(403, "That code is not good", "<p><a href=\"/forgot\">Ask for another one</a></p>");
        passwords.put(user, password);
        return Web.page("Your password is new", "<p><a href=\"/\">Log in</a></p>");
    }

    /** There are no real emails here. They all go to a file. */
    static void email(String user, String text) throws IOException {
        Files.writeString(Path.of("/var/log/site/emails.log"), "To: " + user + "  " + text + "\n", StandardOpenOption.CREATE, StandardOpenOption.APPEND);
    }
}
