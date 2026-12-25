import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
import java.util.regex.Pattern;

/** The new website of Lantern Supplies, in Java. Two old pages are still in PHP, in the folder "old". */
public class App {

    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.get("/", safely(App::home));
        web.get("/old", safely(request -> Php.run("old/index.php", request)));
        web.get("/gift", safely(request -> Php.run("old/gift.php", request)));
        web.get("/leaflet", safely(App::leaflet));
        web.get("/card", safely(App::card));
        web.start(80);
    }

    /** Every page goes through here. When one fails, the visitor gets a reference and the team gets the reason. */
    static Web.Handler safely(Web.Handler page) {
        return request -> {
            try { return page.handle(request); }
            catch (IllegalArgumentException e) { return Web.page(400, "We do not understand that", ""); }
            catch (Exception e) {
                String reference = UUID.randomUUID().toString().substring(0, 8);
                System.err.println(reference + " " + e);
                return Web.page(500, "This page has failed", "<p>It is our fault. If you call us, tell us this reference: " + reference + "</p>");
            }
        };
    }

    static Web.Reply home(Web.Request request) {
        return Web.page("Lantern Supplies", """
            <p><a href="/old?page=hours.php">Opening hours</a> &middot; <a href="/old?page=where.php">Where we are</a> &middot; <a href="/old?page=returns.php">Returns</a></p>
            <p>Leaflets: <a href="/leaflet?name=lamp.txt">Lamps</a> &middot; <a href="/leaflet?name=ship%20lamp.txt">The ship lamp</a></p>
            <form action="/gift"><p><label>Your gift card: <input name="code"></label> <button>Use it</button></p></form>
            <form action="/card">
              <p>A card for your present. <label>For: <input name="to" value="Noa"></label></p>
              <p><label>Your message: <input name="message" size="40"></label> <button>See the card</button></p>
            </form>""");
    }

    /** One leaflet: /leaflet?name=lamp.txt */
    static Web.Reply leaflet(Web.Request request) throws Exception {
        String name = request.query.getOrDefault("name", "");
        name = name.replace("../", "");                                                   // 2022: somebody went up with ../
        if (name.contains("office")) return Web.page(400, "Not that one", "");            // 2023: somebody asked for the office
        name = URLDecoder.decode(name, StandardCharsets.UTF_8);                           // 2024: the telephone app writes %2520 for a space
        if (!Pattern.compile("[a-z ]+[.]txt").matcher(name).find()) return Web.page(400, "Not that one", "");   // 2025: only names such as lamp.txt
        Path file = Path.of("leaflets/" + name);
        if (!Files.isRegularFile(file)) return Web.page(404, "We do not have that leaflet", "");
        return Web.page("Leaflet", "<pre>" + Web.escape(Files.readString(file)) + "</pre>");
    }

    /** The card that goes inside of a present: /card?to=Noa&message=Happy%20birthday */
    static Web.Reply card(Web.Request request) throws Exception {
        String message = request.query.getOrDefault("message", "");
        Map<String, String> values = Table.find("gifts.csv", "what", "Reading lamp");
        values.put("to", request.query.getOrDefault("to", "you"));
        String text = Template.fill("For {{to}}, with a {{what}}.\n" + message + "\nLantern Supplies", values);
        return Web.page("Your card", "<pre>" + Web.escape(text) + "</pre>");
    }
}
