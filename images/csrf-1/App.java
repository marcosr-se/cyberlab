import java.nio.file.*;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

/** The account of a customer: where we send their orders, and a way of cancelling them. */
public class App {

    /** The key is a long number that only goes in the email of that order. */
    record Order(int id, String user, String what, String key) { }

    /** The token is a long number that belongs to one session. Nobody uses it yet. */
    record Session(String user, String token) { }

    static final Map<Integer, Order> orders = new TreeMap<>();
    static final Set<Integer> cancelled = ConcurrentHashMap.newKeySet();
    static final Map<String, Session> sessions = new ConcurrentHashMap<>();   // session number -> who, and their token
    static final Map<String, String> passwords = Map.of("mia", "mia123", "leo", "leo-9Tq", "sara", "sara-4Kd");
    static final Map<String, String> addresses = new ConcurrentHashMap<>(Map.of("mia", "Harbour street 4", "leo", "Mill road 12", "sara", "Hill square 1"));

    public static void main(String[] args) throws Exception {
        for (String line : Files.readAllLines(Path.of("orders.csv"))) {
            String[] part = line.split(";");
            orders.put(Integer.parseInt(part[0]), new Order(Integer.parseInt(part[0]), part[1], part[2], part[3]));
        }
        Web web = new Web();
        web.get("/", App::home);
        web.post("/login", App::login);
        web.get("/account", App::account);
        web.post("/address", App::changeAddress);
        web.get("/cancel", App::cancel);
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
        String user = request.form.getOrDefault("user", "");
        if (!request.form.getOrDefault("password", "").equals(passwords.get(user)))
            return Web.page(401, "That user and that password do not go together", "<p><a href=\"/\">Try again</a></p>");
        String number = UUID.randomUUID().toString();
        sessions.put(number, new Session(user, UUID.randomUUID().toString()));
        return Web.redirect("/account").header("Set-Cookie", "session=" + number + "; HttpOnly");
    }

    /** The session of who is asking, or null if they have not logged in. */
    static Session current(Web.Request request) {
        Session session = sessions.get(request.cookies.getOrDefault("session", ""));
        if (session != null) request.user = session.user();
        return session;
    }

    static Web.Reply account(Web.Request request) {
        Session session = current(request);
        if (session == null) return Web.redirect("/");
        StringBuilder list = new StringBuilder();
        for (Order o : orders.values())
            if (o.user().equals(session.user()))
                list.append("<li>Order %d: %s%s</li>\n".formatted(o.id(), o.what(), cancelled.contains(o.id()) ? ", <b>cancelled</b>" : ""));
        return Web.page("Hello, " + session.user(), """
            <ul>
            %s</ul>
            <p>We send them to: <b>%s</b></p>
            <form method="post" action="/address">
              <p><label>New address <input name="address"></label> <button>Change it</button></p>
            </form>""".formatted(list, Web.escape(addresses.get(session.user()))));
    }

    static Web.Reply changeAddress(Web.Request request) {
        Session session = current(request);
        if (session == null) return Web.redirect("/");
        String address = request.form.getOrDefault("address", "").strip();
        if (address.isEmpty()) return Web.page(400, "We need an address", "<p><a href=\"/account\">Back</a></p>");
        addresses.put(session.user(), address);
        return Web.redirect("/account");
    }

    /** The link of the email: /cancel?order=1042&key=… */
    static Web.Reply cancel(Web.Request request) {
        Order order = find(request.query);
        if (order == null) return Web.page(404, "We do not have that order", "");
        cancelled.add(order.id());
        return Web.page("Order " + order.id() + " is cancelled", "<p>" + order.what() + "</p>");
    }

    /** Looks for the order in what has arrived. The key has to be the one of that order. */
    static Order find(Map<String, String> sent) {
        for (Order o : orders.values())
            if (("" + o.id()).equals(sent.get("order")) && o.key().equals(sent.get("key"))) return o;
        return null;
    }
}
