import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.security.*;
import java.time.Instant;
import java.util.*;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

/** The page of the people who work at Lantern Supplies. They come in with a card that the shop has signed. */
public class App {

    static String secret;

    public static void main(String[] args) throws Exception {
        secret = Files.readString(Path.of("secret.txt")).strip();
        Web web = new Web();
        web.get("/", App::home);
        web.post("/login", App::login);
        web.get("/takings", App::takings);
        web.start(80);
    }

    static Web.Reply home(Web.Request request) {
        return Web.page("Lantern Supplies: for the staff", """
            <form method="post" action="/login">
              <p><label>User <input name="user"></label></p>
              <p><label>Password <input name="password" type="password"></label></p>
              <button>Log in</button>
            </form>""");
    }

    static Web.Reply login(Web.Request request) throws Exception {
        String user = request.form.getOrDefault("user", ""), password = request.form.getOrDefault("password", "");
        String[] person = person(user);
        if (person == null || !person[2].equals(password)) return Web.page(401, "That is not correct", "<p><a href=\"/\">Try again</a></p>");
        return Web.redirect("/takings").header("Set-Cookie", "card=" + make(user, person[1]) + "; HttpOnly; SameSite=Lax");
    }

    static Web.Reply takings(Web.Request request) throws Exception {
        Map<String, String> card = read(request.cookies.getOrDefault("card", ""));
        if (card == null) return Web.page(401, "Who are you?", "<p><a href=\"/\">Log in</a></p>");
        request.user = card.get("name");
        if (!"boss".equals(card.get("role"))) return Web.page(403, "This page is for the boss", "<p><a href=\"/\">Back</a></p>");
        return Web.page("Takings of today", "<p>Hello, %s.</p>\n<p>%s</p>".formatted(Web.escape(card.get("name")), Files.readString(Path.of("takings.txt"))));
    }

    /** Name, role and password of somebody who works here today, or null. */
    static String[] person(String name) throws Exception {
        for (String line : Files.readAllLines(Path.of("staff.csv"))) if (line.split(",")[0].equals(name)) return line.split(",");
        return null;
    }

    /** A new card. It has three parts: how it is signed, what it says, and the signature. */
    static String make(String name, String role) throws Exception {
        Map<String, Object> says = new LinkedHashMap<>();
        says.put("card", 1000 + new SecureRandom().nextInt(9000));
        says.put("name", name);
        says.put("role", role);
        String text = pack("{\"alg\":\"HS256\"}") + "." + pack(Json.write(says));
        return text + "." + sign(text);
    }

    /** What a card says, or null if it is not one of ours. */
    static Map<String, String> read(String card) throws Exception {
        String[] part = card.split("\\.", -1);
        if (part.length != 3) return null;
        String way = Json.read(unpack(part[0])).get("alg");
        if ("HS256".equals(way) && !part[2].equals(sign(part[0] + "." + part[1]))) return null;
        return Json.read(unpack(part[1]));
    }

    /** The signature of a text: a hash of the text and the secret together. */
    static String sign(String text) throws Exception {
        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
        return Base64.getUrlEncoder().withoutPadding().encodeToString(mac.doFinal(text.getBytes(StandardCharsets.UTF_8)));
    }

    static String pack(String text) { return Base64.getUrlEncoder().withoutPadding().encodeToString(text.getBytes(StandardCharsets.UTF_8)); }

    static String unpack(String part) {
        try { return new String(Base64.getUrlDecoder().decode(part), StandardCharsets.UTF_8); }
        catch (IllegalArgumentException e) { return ""; }
    }
}
