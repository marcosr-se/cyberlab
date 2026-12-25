import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.security.*;
import java.time.Instant;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import javax.xml.parsers.*;
import org.w3c.dom.*;

/** Vega Repairs: a customer asks for a repair, follows it, and pays with a coupon. */
public class App {

    static final Map<String, Integer> money = new ConcurrentHashMap<>();      // customer -> euros in their account
    static final Set<String> used = ConcurrentHashMap.newKeySet();            // the coupons that have been used
    static final String BACK = "<p><a href=\"/\">Back</a></p>";
    static String secret;

    public static void main(String[] args) throws Exception {
        secret = Files.readString(Path.of("secret.txt")).strip();
        Web web = new Web();
        web.get("/", safely(App::home));
        web.post("/login", safely(App::login));
        web.get("/account", safely(App::account));
        web.get("/repair", safely(App::repair));
        web.get("/photo", safely(App::photo));
        web.post("/parts", safely(App::parts));
        web.post("/draft/keep", safely(App::keepDraft));
        web.post("/draft/open", safely(App::openDraft));
        web.post("/coupon", safely(App::coupon));
        web.get("/api/repairs/*", safely(App::apiRepair));
        web.on("PATCH", "/api/me", safely(App::apiMe));
        web.start(80);
    }

    /** If a page fails, we want to know why. */
    static Web.Handler safely(Web.Handler page) {
        return request -> {
            try {
                return page.handle(request);
            } catch (Exception e) {
                StringWriter why = new StringWriter();
                e.printStackTrace(new PrintWriter(why));
                System.err.println(why);
                return Web.page(500, "Something has gone wrong", "<pre>" + Web.escape(why.toString()) + "</pre>" + BACK);
            }
        };
    }

    // ---------------------------------------------------------------- who is who

    static Web.Reply login(Web.Request request) throws Exception {
        String user = request.form.getOrDefault("user", ""), password = request.form.getOrDefault("password", "");
        Map<String, String> person = Table.find("customers.csv", "customer", user);
        if (person == null || !MessageDigest.isEqual(person.get("password").getBytes(), password.getBytes()))
            return Web.page(401, "That is not correct", BACK);
        Map<String, Object> says = new LinkedHashMap<>();
        says.put("name", user);
        says.put("exp", Instant.now().getEpochSecond() + 3600);               // one hour
        String text = pack("{\"alg\":\"HS256\"}") + "." + pack(Json.write(says));
        return Web.redirect("/account").header("Set-Cookie", "card=" + text + "." + sign(text) + "; HttpOnly; SameSite=Lax");
    }

    /** The customer who is asking, or null. */
    static String customer(Web.Request request) throws Exception {
        String[] part = request.cookies.getOrDefault("card", "").split("\\.", -1);
        if (part.length != 3) return null;
        if (!MessageDigest.isEqual(part[2].getBytes(), sign(part[0] + "." + part[1]).getBytes())) return null;
        Map<String, String> says = Json.read(new String(Base64.getUrlDecoder().decode(part[1]), StandardCharsets.UTF_8));
        return request.user = says.get("name");
    }

    static String sign(String text) throws Exception {
        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
        return Base64.getUrlEncoder().withoutPadding().encodeToString(mac.doFinal(text.getBytes(StandardCharsets.UTF_8)));
    }

    static String pack(String text) { return Base64.getUrlEncoder().withoutPadding().encodeToString(text.getBytes(StandardCharsets.UTF_8)); }

    // ---------------------------------------------------------------- the pages

    static Web.Reply home(Web.Request request) throws IOException {
        return Web.page("Vega Repairs", """
            <p><i>%s</i></p>
            <form method="post" action="/login"><p>User <input name="user" size="8"> Password <input name="password" type="password" size="8"> <button>Log in</button></p></form>
            <form action="/photo"><p>The photo of your lamp is in <input name="from" size="40" value="http://photos.example/lamp.png"> <button>See it</button></p></form>
            <form method="post" action="/draft/keep"><p>I want to repair <input name="what" size="12">. What happens: <input name="problem" size="30"> <button>Keep it in a file</button></p></form>
            <form method="post" action="/draft/open" enctype="multipart/form-data"><p>I had a draft <input type="file" name="file"> <button>Open it</button></p></form>
            <form method="post" action="/parts" enctype="multipart/form-data"><p>For suppliers, your parts in XML <input type="file" name="list"> <button>Send</button></p></form>"""
            .formatted(Web.escape(Files.readString(Path.of("board.txt")))));
    }

    static Web.Reply account(Web.Request request) throws Exception {
        String customer = customer(request);
        if (customer == null) return Web.redirect("/");
        return Web.page("Hello, " + customer, """
            <p>In your account: <b>%d euros</b></p>
            <form method="post" action="/coupon"><p>I have a coupon <input name="code" size="10"> <button>Use it</button></p></form>
            <form action="/repair"><p>My repair number <input name="number" size="5"> <button>See it</button></p></form>""".formatted(money.getOrDefault(customer, 0)));
    }

    /** /repair?number=2042 */
    static Web.Reply repair(Web.Request request) throws Exception {
        String customer = customer(request);
        if (customer == null) return Web.redirect("/");
        int number = Integer.parseInt(request.query.getOrDefault("number", ""));
        Map<String, String> repair = Table.find("repairs.csv", "number", "" + number);
        if (repair == null || !repair.get("customer").equals(customer)) return Web.page(404, "You do not have that repair", BACK);
        return Web.page("Repair " + number, "<p>%s: %s, %s euros</p>".formatted(Web.escape(repair.get("what")), Web.escape(repair.get("status")), Web.escape(repair.get("price"))) + BACK);
    }

    /** The photo is in another place, and we bring it. Never from inside of our network. */
    static Web.Reply photo(Web.Request request) throws Exception {
        URI page = URI.create(request.query.getOrDefault("from", ""));
        if (page.getHost() == null || inside(Street.lookup(page.getHost()))) return Web.page(400, "We cannot go there", BACK);
        for (int jump = 0; jump < 5; jump++) {
            Street.Answer answer = Street.get(Street.lookup(page.getHost()), page);
            if (answer.location() == null) return new Web.Reply(answer.status(), answer.body(), answer.type());
            page = page.resolve(answer.location());
        }
        return Web.page(400, "That photo is too far", BACK);
    }

    static boolean inside(InetAddress a) { return a.isLoopbackAddress() || a.isAnyLocalAddress() || a.isSiteLocalAddress() || a.isLinkLocalAddress(); }

    /** A supplier sends the list of the parts that they have: <parts><part>glass</part>…</parts> */
    static Web.Reply parts(Web.Request request) throws Exception {
        Web.Upload file = request.files.get("list");
        if (file == null) return Web.page(400, "We need a file", BACK);
        Document list = DocumentBuilderFactory.newInstance().newDocumentBuilder().parse(new ByteArrayInputStream(file.data()));
        NodeList parts = list.getElementsByTagName("part");
        StringBuilder rows = new StringBuilder();
        for (int i = 0; i < parts.getLength(); i++) rows.append("<li>").append(Web.escape(parts.item(i).getTextContent())).append("</li>\n");
        return Web.page("Thank you. Your parts:", "<ul>\n" + rows + "</ul>" + BACK);
    }

    // ---------------------------------------------------------------- the drafts

    static Web.Reply keepDraft(Web.Request request) throws IOException {
        ByteArrayOutputStream bytes = new ByteArrayOutputStream();
        try (ObjectOutputStream out = new ObjectOutputStream(bytes)) {
            out.writeObject(new Draft(request.form.getOrDefault("what", ""), request.form.getOrDefault("problem", "")));
        }
        return new Web.Reply(200, bytes.toByteArray(), "application/octet-stream").header("Content-Disposition", "attachment; filename=\"draft.sav\"");
    }

    static Web.Reply openDraft(Web.Request request) throws Exception {
        Web.Upload file = request.files.get("file");
        if (file == null) return Web.page(400, "We need a file", BACK);
        try (ObjectInputStream in = new ObjectInputStream(new ByteArrayInputStream(file.data()))) {
            Draft draft = (Draft) in.readObject();
            return Web.page("Your draft", "<p>%s: %s</p>".formatted(Web.escape(draft.what), Web.escape(draft.problem)) + BACK);
        } catch (ClassCastException | ObjectStreamException e) {
            return Web.page(400, "That is not a draft", BACK);
        }
    }

    // ---------------------------------------------------------------- the money

    /** Each coupon is worth 10 euros, one time. */
    static Web.Reply coupon(Web.Request request) throws Exception {
        String customer = customer(request);
        if (customer == null) return Web.redirect("/");
        String code = request.form.getOrDefault("code", "");
        if (Table.find("coupons.csv", "code", code) == null) return Web.page(404, "We do not have that coupon", BACK);
        if (used.contains(code)) return Web.page(409, "That coupon has been used", BACK);
        askLantern(code);
        used.add(code);
        money.merge(customer, 10, Integer::sum);
        return Web.page("You have 10 euros more", BACK);
    }

    /** The coupons are of Lantern Supplies. We tell them, and it takes a moment. */
    static void askLantern(String code) throws InterruptedException { Thread.sleep(60); }

    // ---------------------------------------------------------------- the app of the telephone

    /** The app shows what it is, how it is going and the price. */
    static Web.Reply apiRepair(Web.Request request) throws Exception {
        String customer = customer(request);
        if (customer == null) return Web.json(401, "{\"error\":\"log in\"}");
        Map<String, String> repair = Table.find("repairs.csv", "number", request.last());
        if (repair == null || !repair.get("customer").equals(customer)) return Web.json(404, "{\"error\":\"you do not have that repair\"}");
        return Web.json(200, Json.write(repair));
    }

    /** The customer changes their city. */
    static Web.Reply apiMe(Web.Request request) throws Exception {
        String customer = customer(request);
        if (customer == null) return Web.json(401, "{\"error\":\"log in\"}");
        String city = Json.read(request.text).get("city");
        if (city == null || !city.matches("[\\p{L} -]{2,40}")) return Web.json(400, "{\"error\":\"which city?\"}");
        Map<String, String> person = Table.find("customers.csv", "customer", customer);
        person.put("city", city);
        Table.change("customers.csv", "customer", customer, person);
        return Web.json(200, Json.write(Map.of("city", city)));
    }
}
