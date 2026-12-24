import java.io.FileReader;
import java.util.Properties;

/** The website of the Lantern weather station. */
public class App {
    public static void main(String[] args) throws Exception {
        Properties data = new Properties();
        try (FileReader file = new FileReader("site.properties")) { data.load(file); }
        Web web = new Web();

        web.get("/", q -> Web.page("Lantern Weather Station", """
            <p>We watch the sky so that you do not have to.</p>
            <ul>
              <li><a href="/forecast?day=today">Forecast</a></li>
              <li><a href="/door">Staff door</a></li>
              <li><a href="/lounge">Lounge</a></li>
              <li><a href="/old-news">News</a></li>
            </ul>
            <!-- Note for the developers: remove this before publishing. %s -->""".formatted(data.getProperty("comment")))
            .header("X-Station-Note", data.getProperty("header")));

        web.get("/forecast", q -> {
            String day = q.query.getOrDefault("day", "today").toLowerCase();
            String text = day.equals(data.getProperty("day")) ? "Storm warning! " + data.getProperty("query") : "Nothing special.";
            return Web.page("Forecast for " + day, "<p>" + text + "</p>\n<p>You can ask for any day of the week, from monday to sunday.</p>");
        });

        web.get("/door", q -> Web.page("Staff door", """
            <p>Today's word is <b>%s</b>.</p>
            <form method="post" action="/door">
              <label>Word: <input name="word" disabled></label>
              <button disabled>Open</button>
            </form>
            <p>The form is out of order. Come back tomorrow.</p>""".formatted(data.getProperty("word"))));

        web.post("/door", q -> data.getProperty("word").equals(q.form.get("word"))
            ? Web.page("The door opens", "<p>" + data.getProperty("post") + "</p>")
            : Web.page(403, "The door stays closed", "<p>I expected a field called <code>word</code> with today's word.</p>"));

        web.get("/lounge", q -> {
            String role = q.cookies.get("role");
            if (role == null) return Web.page("Lounge", "<p>Welcome, guest. Reload the page.</p>").header("Set-Cookie", "role=guest");
            if (role.equals("staff")) return Web.page("Staff lounge", "<p>There is coffee. " + data.getProperty("cookie") + "</p>");
            return Web.page("Lounge", "<p>Your role is <b>" + Web.escape(role) + "</b>. The coffee is only for <b>staff</b>.</p>");
        });

        web.get("/old-news", q -> Web.redirect("/news"));
        web.get("/news", q -> Web.page("News", "<p>We have moved the news here. " + data.getProperty("redirect") + "</p>"));

        web.start(80);
    }
}
