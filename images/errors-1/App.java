import java.io.*;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

/** The website of the Lantern weather station: visits for everybody, and a console for the team. */
public class App {

    static final Map<String, String> sessions = new ConcurrentHashMap<>();   // session number -> user
    static final Properties settings = new Properties();
    static String password;

    public static void main(String[] args) throws Exception {
        try (Reader file = Files.newBufferedReader(Path.of("/srv/site/station.properties"))) { settings.load(file); }
        password = adminPassword();
        Web web = new Web();
        web.get("/", safely(App::home));
        web.get("/visit", safely(App::visit));
        web.get("/manual", safely(App::manual));
        web.get("/status", safely(App::status));
        web.get("/console", safely(App::console));
        web.post("/login", safely(App::login));
        web.start(80);
    }

    /** Every page goes through here. When one of them fails, failed() writes the answer. */
    static Web.Handler safely(Web.Handler page) {
        return request -> {
            try { return page.handle(request); }
            catch (Exception e) { return failed(request, e); }
        };
    }

    /** The answer when a page has failed. */
    static Web.Reply failed(Web.Request request, Exception e) {
        StringWriter trace = new StringWriter();
        e.printStackTrace(new PrintWriter(trace));
        return Web.page(500, "This page has failed", "<pre>" + Web.escape(trace.toString()) + "</pre>");
    }

    static Web.Reply home(Web.Request request) {
        return Web.page("Lantern weather station", """
            <p>The station opens its doors in January. Choose a day to see the hour and the free places.</p>
            <form action="/visit">
              <p><label>Day <input name="day" type="number" min="1" max="31" value="14"></label> <button>Look</button></p>
            </form>
            <p><a href="/manual">Manual of the station</a> &middot; <a href="/console">Console for the team</a></p>""");
    }

    static Web.Reply visit(Web.Request request) {
        int day = Integer.parseInt(request.query.get("day"));
        String[] part = readDay(day).split(" ");
        int places = Integer.parseInt(part[1]);
        return Web.page("Day " + day + " of January", "<p>The visit starts at <b>%s</b>. Free places: <b>%d</b>.</p>"
            .formatted(part[0], places));
    }

    /** Each day has a file with the hour and the free places, such as "10:30 12". */
    static String readDay(int day) {
        try {
            return Files.readString(Path.of("/srv/site/visits/" + day + ".txt")).strip();
        } catch (IOException e) {
            throw new IllegalStateException("No file for day " + day + ". To see all the settings: /status", e);
        }
    }

    static Web.Reply manual(Web.Request request) {
        return Web.page("Manual of the station, model L-200", """
            <h2>1. Where to put it</h2><p>In the open air, far from walls and trees, at two metres from the ground.</p>
            <h2>2. The first day</h2><p>Open the console of its website. The station comes with the user <b>admin</b> and the
            password <b>lantern-200</b>. Remember to change it.</p>
            <h2>3. Every month</h2><p>Clean the rain gauge, and look for insects in it.</p>""");
    }

    /** For the team: how the site is set up. Nothing links to it. */
    static Web.Reply status(Web.Request request) {
        StringBuilder rows = new StringBuilder();
        for (String name : new TreeSet<>(settings.stringPropertyNames()))
            rows.append("<tr><th>%s</th><td>%s</td></tr>\n".formatted(name, Web.escape(settings.getProperty(name))));
        return Web.page("Settings of the site", "<table>\n" + rows + "</table>");
    }

    /** Says who is asking, or null if they have not logged in. */
    static String currentUser(Web.Request request) {
        String user = sessions.get(request.cookies.getOrDefault("session", ""));
        if (user != null) request.user = user;
        return user;
    }

    static Web.Reply console(Web.Request request) throws Exception {
        String user = currentUser(request);
        if (user == null) return Web.page("Console", """
            <form method="post" action="/login">
              <p><label>User <input name="user"></label></p>
              <p><label>Password <input name="password" type="password"></label></p>
              <button>Log in</button>
            </form>""");
        return Web.page("Console of the station", "<p>Hello, %s. The station is working.</p>\n<p>Code to open the door of the tower: <b>%s</b></p>"
            .formatted(user, Files.readString(Path.of("/srv/site/private/door.txt")).strip()));
    }

    static Web.Reply login(Web.Request request) {
        String user = request.form.get("user");
        if (!user.equals("admin") || !password.equals(request.form.get("password")))
            return Web.page(401, "Wrong user or password", "<p><a href=\"/console\">Try again</a></p>");
        String session = UUID.randomUUID().toString();
        sessions.put(session, user);
        return Web.redirect("/console").header("Set-Cookie", "session=" + session + "; HttpOnly; SameSite=Lax");
    }

    /** The password of the console is in a file. If there is no file yet, it is the one of the manual. */
    static String adminPassword() throws Exception {
        Path file = Path.of("/srv/site/private/password.txt");
        if (!Files.exists(file)) return "lantern-200";
        return Files.readString(file).strip();
    }
}
