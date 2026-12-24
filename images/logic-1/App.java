import java.io.*;
import java.nio.file.*;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

/** The shop of Lantern Supplies: customers pay with the money of their account, and with gift vouchers. */
public class App {

    record Product(String name, String text, int euros) { }

    static final List<Product> products = List.of(new Product("lamp", "Storm lamp", 35),
        new Product("cable", "Cable, one metre", 10), new Product("station", "Weather station L-200", 1900));

    static final Map<String, String> passwords = Map.of("mia", "mia123", "leo", "leo-9Tq", "sara", "sara-4Kd",
        "tom", "tom-7Wz", "nina", "nina-2Xb", "omar", "omar-5Rf");
    static final Map<String, String> sessions = new ConcurrentHashMap<>();          // session number -> user
    // Omar buys for all the schools of the city.
    static final Map<String, Integer> money = new ConcurrentHashMap<>(Map.of("mia", 40, "leo", 60, "sara", 25, "tom", 80, "nina", 35, "omar", 900_000));
    static final Map<String, List<String>> movements = new ConcurrentHashMap<>();   // user -> what happened with the money

    static final Map<String, Integer> vouchers = new ConcurrentHashMap<>();         // code -> euros
    static final Map<String, String> presents = new LinkedHashMap<>();              // code -> the customer who received it
    static final Set<String> used = ConcurrentHashMap.newKeySet();                  // the codes that have been used

    static final Properties secrets = new Properties();

    public static void main(String[] args) throws Exception {
        for (String line : Files.readAllLines(Path.of("vouchers.csv"))) {
            String[] part = line.split(";");
            vouchers.put(part[0], Integer.parseInt(part[1]));
            presents.put(part[0], part[2]);
        }
        try (Reader file = Files.newBufferedReader(Path.of("secrets.properties"))) { secrets.load(file); }
        Web web = new Web();
        web.get("/", App::home);
        web.post("/login", App::login);
        web.get("/shop", App::shop);
        web.post("/order", App::order);
        web.post("/voucher", App::voucher);
        web.get("/account", App::account);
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
            <p>Log in to buy, or to use a gift voucher.</p>
            <form method="post" action="/login">
              <p><label>User <input name="user"></label></p>
              <p><label>Password <input name="password" type="password"></label></p>
              <button>Log in</button>
            </form>""");
    }

    static Web.Reply login(Web.Request request) {
        String user = request.form.getOrDefault("user", "");
        if (!passwords.containsKey(user) || !passwords.get(user).equals(request.form.get("password")))
            return Web.page(401, "Wrong user or password", "<p><a href=\"/\">Try again</a></p>");
        String session = UUID.randomUUID().toString();
        sessions.put(session, user);
        return Web.redirect("/shop").header("Set-Cookie", "session=" + session + "; HttpOnly; SameSite=Lax");
    }

    static Web.Reply shop(Web.Request request) {
        if (currentUser(request) == null) return Web.redirect("/");
        StringBuilder rows = new StringBuilder();
        for (Product p : products)
            rows.append("<tr><td>%s</td><td>%d euros</td><td><input name=\"%s\" type=\"number\" min=\"0\" max=\"20\" value=\"0\"></td></tr>\n"
                .formatted(p.text(), p.euros(), p.name()));
        return Web.page("Shop", """
            <form method="post" action="/order">
            <table><tr><th>Product</th><th>Price</th><th>Pieces</th></tr>
            %s</table>
            <p><button>Buy</button></p>
            </form>
            <h2>Gift voucher</h2>
            <form method="post" action="/voucher">
              <p><label>Code <input name="code" placeholder="GIFT-"></label> <button>Use it</button></p>
            </form>
            <p><a href="/account">Your account</a></p>""".formatted(rows));
    }

    static Web.Reply order(Web.Request request) {
        String user = currentUser(request);
        if (user == null) return Web.redirect("/");

        int total = 0;
        String list = "";
        for (Product p : products) {
            int pieces;
            try { pieces = Integer.parseInt(request.form.getOrDefault(p.name(), "0")); }
            catch (NumberFormatException e) { return Web.page(400, "Write the pieces with a number", BACK); }
            total += pieces * p.euros();
            if (pieces != 0) list += "<li>%d &times; %s</li>\n".formatted(pieces, p.text());
            if (pieces > 0 && p.name().equals("station")) list += "<li>Code to collect the station: " + secrets.getProperty("station") + "</li>\n";
        }

        if (!pay(user, total)) return Web.page(400, "You do not have enough money", BACK);
        return Web.page("Order accepted", "<ul>\n" + list + "</ul>\n<p>Total: <b>" + total + "</b> euros.</p>" + BACK);
    }

    static final String BACK = "<p><a href=\"/shop\">Shop</a> &middot; <a href=\"/account\">Your account</a></p>";

    /** Takes the money, if there is enough. With "synchronized", only one request at a time can be in here. */
    static synchronized boolean pay(String user, int euros) {
        if (money.get(user) < euros) return false;
        move(user, -euros, "order");
        return true;
    }

    static Web.Reply voucher(Web.Request request) throws Exception {
        String user = currentUser(request);
        if (user == null) return Web.redirect("/");

        String code = request.form.getOrDefault("code", "").strip();
        if (!vouchers.containsKey(code)) return Web.page(404, "There is no voucher with that code", BACK);

        if (used.contains(code)) {
            log(user, code, "refused");
            return Web.page(409, "This voucher has already been used", BACK);
        }
        askTheBank(code);
        used.add(code);

        int euros = vouchers.get(code);
        move(user, euros, "voucher " + code);
        log(user, code, "accepted");
        return Web.page("Voucher accepted", "<p>You have <b>" + euros + "</b> euros more.</p>" + BACK);
    }

    /** The bank says if somebody paid for this voucher in the shop. It is slow. */
    static void askTheBank(String code) throws InterruptedException {
        Thread.sleep(1500);
    }

    /** Changes the money of a customer, and writes it down for their account. */
    static void move(String user, int euros, String why) {
        money.merge(user, euros, Integer::sum);
        movements.computeIfAbsent(user, u -> Collections.synchronizedList(new ArrayList<>())).add("%+d euros, %s".formatted(euros, why));
    }

    static Web.Reply account(Web.Request request) {
        String user = currentUser(request);
        if (user == null) return Web.redirect("/");
        StringBuilder page = new StringBuilder("<p>Money: <b>" + money.get(user) + "</b> euros.</p>\n<h2>Your gift vouchers</h2>\n<ul>\n");
        presents.forEach((code, owner) -> { if (owner.equals(user)) page.append("<li>" + code + (used.contains(code) ? " (used)" : "") + "</li>\n"); });
        page.append("</ul>\n<h2>Movements</h2>\n<ul>\n");
        List<String> all = List.copyOf(movements.getOrDefault(user, List.of()));
        for (String m : all) page.append("<li>" + m + "</li>\n");
        page.append("</ul>\n");
        // The bank compares its papers later, when the money has already gone.
        if (all.stream().filter(m -> m.contains("voucher")).distinct().count() < all.stream().filter(m -> m.contains("voucher")).count())
            page.append("<p>Letter from the bank: <i>we have paid the same voucher more than once. Our case number is <b>"
                + secrets.getProperty("bank") + "</b>.</i></p>\n");
        return Web.page("Account of " + user, page + "<p><a href=\"/shop\">Shop</a></p>");
    }

    /** The access log knows which page was asked for. This one knows what the shop decided. */
    static synchronized void log(String user, String code, String result) {
        String line = Instant.now().truncatedTo(ChronoUnit.SECONDS) + " " + user + " " + code + " " + result + "\n";
        try { Files.writeString(Path.of("/var/log/site/vouchers.log"), line, StandardOpenOption.CREATE, StandardOpenOption.APPEND); }
        catch (IOException e) { e.printStackTrace(); }
    }
}
