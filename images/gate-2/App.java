import java.nio.file.*;
import java.sql.*;
import java.util.*;
import java.util.concurrent.*;

/** The website of the harbour office: boats, places for them, papers and a board. It opens on Monday. */
public class App {

    record Session(String user, String token) { }
    record Booking(int id, String owner, String boat, String place, int days, boolean cancelled) { }

    static final Map<String, String> passwords = Map.of("mia", "mia123", "leo", "leo-9Tq", "sara", "sara-4Kd", "office", "office-2Bv");
    static final Map<String, Session> sessions = new ConcurrentHashMap<>();   // session number -> who, and their token

    public static void main(String[] args) throws Exception {
        try (Connection db = connect(); Statement run = db.createStatement()) { run.execute(Files.readString(Path.of("harbour.sql"))); }
        Web web = new Web();
        web.get("/", safely(App::home));
        web.post("/login", safely(App::login));
        web.get("/logout", safely(App::logout));
        web.get("/boats", safely(App::boats));
        web.get("/paper", safely(App::paper));
        web.get("/bookings", safely(App::bookings));
        web.get("/booking", safely(App::booking));
        web.get("/cancel", safely(App::cancel));
        web.get("/board", safely(App::board));
        web.post("/board", safely(App::write));
        web.get("/all-bookings", safely(App::everything));    // for the tests of the summer
        web.start(80);
    }

    static Connection connect() throws SQLException {
        return DriverManager.getConnection("jdbc:h2:mem:harbour;DB_CLOSE_DELAY=-1;IGNORECASE=TRUE", "sa", "");
    }

    /** When a page fails, the visitor gets a reference and the team gets the reason. */
    static Web.Handler safely(Web.Handler page) {
        return request -> {
            try { return page.handle(request); }
            catch (NumberFormatException e) { return Web.page(400, "That is not a number", ""); }
            catch (Exception e) {
                String reference = UUID.randomUUID().toString().substring(0, 8);
                System.err.println(reference + " " + e);
                return Web.page(500, "This page has failed", "<p>Tell us this reference: " + reference + "</p>");
            }
        };
    }

    // ----- who is there -----

    static Session current(Web.Request request) {
        Session session = sessions.get(request.cookies.getOrDefault("session", ""));
        if (session != null) request.user = session.user();
        return session;
    }

    static Web.Reply home(Web.Request request) {
        return Web.page("The harbour", """
            <form action="/boats"><p><label>Is this boat in the harbour? <input name="name"></label> <button>Look</button></p></form>
            <p>Papers: <a href="/paper?file=rules.txt">the rules</a> &middot; <a href="/paper?file=prices.txt">the prices</a> &middot; <a href="/board">The board</a></p>
            <form method="post" action="/login">
              <p><label>User <input name="user"></label> <label>Password <input name="password" type="password"></label> <button>Log in</button></p>
            </form>""");
    }

    static Web.Reply login(Web.Request request) {
        String user = request.form.getOrDefault("user", "");
        if (!request.form.getOrDefault("password", "").equals(passwords.get(user)))
            return Web.page(401, "That user and that password do not go together", "<p><a href=\"/\">Try again</a></p>");
        String number = UUID.randomUUID().toString();
        sessions.put(number, new Session(user, UUID.randomUUID().toString()));
        return Web.redirect("/bookings").header("Set-Cookie", "session=" + number + "; HttpOnly");
    }

    static Web.Reply logout(Web.Request request) {
        return Web.redirect("/").header("Set-Cookie", "session=; Max-Age=0; HttpOnly");
    }

    // ----- for everybody -----

    /** /boats?name=gull   Some owners do not want their boat to be found. */
    static Web.Reply boats(Web.Request request) throws SQLException {
        String name = request.query.getOrDefault("name", "");
        StringBuilder list = new StringBuilder();
        try (Connection db = connect(); Statement ask = db.createStatement()) {
            ResultSet row = ask.executeQuery("SELECT name, place FROM boats WHERE private = FALSE AND name LIKE '%" + name + "%' ORDER BY name");
            while (row.next()) list.append("<li>").append(Web.escape(row.getString("name") + ", place " + row.getString("place"))).append("</li>\n");
        }
        return Web.page("Boats with " + name, list.isEmpty() ? "<p>There is no boat with that name.</p>" : "<ul>\n" + list + "</ul>");
    }

    /** /paper?file=rules.txt */
    static Web.Reply paper(Web.Request request) throws Exception {
        Path file = Path.of("papers").resolve(request.query.getOrDefault("file", "")).normalize();
        if (!Files.isRegularFile(file)) return Web.page(404, "We do not have that paper", "");
        return Web.page(file.getFileName().toString(), "<pre>" + Web.escape(Files.readString(file)) + "</pre>");
    }

    static Web.Reply board(Web.Request request) throws SQLException {
        StringBuilder list = new StringBuilder();
        try (Connection db = connect(); PreparedStatement ask = db.prepareStatement("SELECT author, text FROM board ORDER BY id")) {
            ResultSet row = ask.executeQuery();
            while (row.next()) list.append("<li><b>" + row.getString("author") + "</b>: " + row.getString("text") + "</li>\n");
        }
        Session session = current(request);
        return Web.page("The board", "<ul>\n" + list + "</ul>\n" + (session == null ? "<p>To write here, log in.</p>" : """
            <form method="post" action="/board">
              <input type="hidden" name="token" value="%s">
              <p><label>Your message <input name="text" size="40"></label> <button>Write</button></p>
            </form>""".formatted(session.token())));
    }

    // ----- for the owners of the boats -----

    static Web.Reply write(Web.Request request) throws SQLException {
        Session session = current(request);
        if (session == null) return Web.redirect("/");
        if (!session.token().equals(request.form.get("token"))) return Web.page(403, "This form does not come from our page", "");
        try (Connection db = connect(); PreparedStatement run = db.prepareStatement("INSERT INTO board (author, text) VALUES (?, ?)")) {
            run.setString(1, session.user());
            run.setString(2, request.form.getOrDefault("text", ""));
            run.executeUpdate();
        }
        return Web.redirect("/board");
    }

    static Web.Reply bookings(Web.Request request) throws SQLException {
        Session session = current(request);
        if (session == null) return Web.redirect("/");
        StringBuilder list = new StringBuilder();
        for (Booking b : load("WHERE owner = ?", session.user())) list.append("<li>" + link(b) + "</li>\n");
        return Web.page("Hello, " + session.user(), "<ul>\n" + list + "</ul>\n<p><a href=\"/board\">The board</a> &middot; <a href=\"/logout\">Log out</a></p>");
    }

    /** /booking?id=7   The office can see them all: it is their work. */
    static Web.Reply booking(Web.Request request) throws SQLException {
        Session session = current(request);
        if (session == null) return Web.redirect("/");
        Booking b = find(request.query.get("id"));
        if (b == null) return Web.page(404, "There is no booking with that number", "");
        return Web.page("Booking " + b.id(), "<p>%s, for %s. Place %s, %d days.</p>\n%s".formatted(Web.escape(b.boat()), Web.escape(b.owner()), b.place(), b.days(),
            b.cancelled() ? "<p><b>Cancelled</b></p>" : "<p><a href=\"/cancel?id=" + b.id() + "\">Cancel it</a></p>"));
    }

    static Web.Reply cancel(Web.Request request) throws SQLException {
        Session session = current(request);
        if (session == null) return Web.redirect("/");
        Booking b = find(request.query.get("id"));
        if (b == null || !(b.owner().equals(session.user()) || session.user().equals("office"))) return Web.page(404, "There is no booking with that number", "");
        try (Connection db = connect(); PreparedStatement run = db.prepareStatement("UPDATE bookings SET cancelled = TRUE WHERE id = ?")) {
            run.setInt(1, b.id());
            run.executeUpdate();
        }
        return Web.redirect("/booking?id=" + b.id());
    }

    static Web.Reply everything(Web.Request request) throws SQLException {
        StringBuilder list = new StringBuilder();
        for (Booking b : load("", null)) list.append("<li>" + link(b) + ", " + Web.escape(b.owner()) + "</li>\n");
        return Web.page("All the bookings", "<ul>\n" + list + "</ul>");
    }

    // ----- the database -----

    static String link(Booking b) { return "<a href=\"/booking?id=" + b.id() + "\">Booking " + b.id() + "</a>: " + Web.escape(b.boat()); }

    static Booking find(String id) throws SQLException {
        List<Booking> found = load("WHERE id = ?", Integer.valueOf(id));
        return found.isEmpty() ? null : found.get(0);
    }

    static List<Booking> load(String where, Object value) throws SQLException {
        List<Booking> list = new ArrayList<>();
        try (Connection db = connect(); PreparedStatement ask = db.prepareStatement("SELECT * FROM bookings " + where + " ORDER BY id")) {
            if (value != null) ask.setObject(1, value);
            ResultSet r = ask.executeQuery();
            while (r.next()) list.add(new Booking(r.getInt("id"), r.getString("owner"), r.getString("boat"), r.getString("place"), r.getInt("days"), r.getBoolean("cancelled")));
        }
        return list;
    }
}
