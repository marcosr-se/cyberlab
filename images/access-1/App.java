import java.nio.file.*;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

/** The shop of Lantern Supplies: customers log in and see their invoices. */
public class App {

    record Invoice(int id, String owner, String text, int euros) { }

    static final Map<Integer, Invoice> invoices = new TreeMap<>();
    static final Map<String, String> sessions = new ConcurrentHashMap<>();   // session number -> user
    // Real shops never keep passwords like this. A later room is about that.
    static final Map<String, String> passwords = Map.of("mia", "mia123", "leo", "leo-9Tq", "sara", "sara-4Kd",
        "tom", "tom-7Wz", "nina", "nina-2Xb", "omar", "omar-5Rf");

    public static void main(String[] args) throws Exception {
        for (String line : Files.readAllLines(Path.of("invoices.csv"))) {
            String[] part = line.split(";");
            int id = Integer.parseInt(part[0]);
            invoices.put(id, new Invoice(id, part[1], part[2], Integer.parseInt(part[3])));
        }
        Web web = new Web();
        web.get("/", App::home);
        web.post("/login", App::login);
        web.get("/invoices", App::list);
        web.get("/invoice", App::invoice);
        web.start(80);
    }

    /** Says who is asking, or null if they have not logged in. */
    static String currentUser(Web.Request request) {
        String user = sessions.get(request.cookies.getOrDefault("session", ""));
        if (user != null) request.user = user;
        return user;
    }

    static Web.Reply home(Web.Request request) {
        return Web.page("Lantern Supplies", """
            <p>Log in to see your invoices.</p>
            <form method="post" action="/login">
              <p><label>User <input name="user"></label></p>
              <p><label>Password <input name="password" type="password"></label></p>
              <button>Log in</button>
            </form>""");
    }

    static Web.Reply login(Web.Request request) {
        String user = request.form.getOrDefault("user", "");
        if (!passwords.containsKey(user) || !passwords.get(user).equals(request.form.get("password")))
            return Web.page(403, "Wrong user or password", "<p><a href=\"/\">Try again</a></p>");
        String session = UUID.randomUUID().toString();
        sessions.put(session, user);
        return Web.redirect("/invoices").header("Set-Cookie", "session=" + session + "; HttpOnly; SameSite=Lax");
    }

    static Web.Reply list(Web.Request request) {
        String user = currentUser(request);
        if (user == null) return Web.redirect("/");
        StringBuilder rows = new StringBuilder();
        for (Invoice i : invoices.values())
            if (i.owner().equals(user))
                rows.append("<li><a href=\"/invoice?id=%d\">Invoice %d</a></li>\n".formatted(i.id(), i.id()));
        return Web.page("Invoices of " + user, "<ul>\n" + rows + "</ul>");
    }

    static Web.Reply invoice(Web.Request request) {
        String user = currentUser(request);
        if (user == null) return Web.redirect("/");

        int id = Integer.parseInt(request.query.getOrDefault("id", "0"));
        Invoice invoice = invoices.get(id);
        if (invoice == null) return Web.page(404, "Invoice not found", "");

        return Web.page("Invoice " + invoice.id(), "<table><tr><th>Customer</th><td>%s</td></tr><tr><th>Order</th><td>%s</td></tr><tr><th>Total</th><td>%d euros</td></tr></table>"
            .formatted(invoice.owner(), Web.escape(invoice.text()), invoice.euros()));
    }
}
