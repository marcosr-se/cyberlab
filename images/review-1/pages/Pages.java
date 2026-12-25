import java.util.*;

/** The pieces of HTML of the shop. */
public class Pages {

    /** /hello?name=Mia */
    static String hello(Visit visit) {
@hello+        String name = Shop.escape(visit.sent("name"));
@hello-        String name = visit.sent("name").strip();
        return "<h1>Hello, %s</h1>".formatted(name);
    }

    /** /search?name=lamp   The box keeps what they wrote. */
    static String box(Visit visit) {
@box+        return "<input name=\"name\" value=\"%s\">".formatted(Shop.escape(visit.sent("name")));
@box-        return "<input name=\"name\" value=\"%s\">".formatted(visit.sent("name").replace("<", "&lt;"));
    }

    /** /search?name=lamp   How many there are. */
    static String results(Visit visit, List<String> found) {
        String what = Shop.escape(visit.sent("name"));
        return "<p>%d things for <b>%s</b></p>".formatted(found.size(), what);
    }

    /** What the customers think. Each opinion was written another day, by somebody who had logged in. */
    static String opinions(List<Map<String, String>> saved) {
        StringBuilder page = new StringBuilder();
        for (Map<String, String> one : saved)
@opinions+            page.append("<p>%s: <q>%s</q></p>\n".formatted(Shop.escape(one.get("author")), Shop.escape(one.get("text"))));
@opinions-            page.append("<p>%s: <q>%s</q></p>\n".formatted(one.get("author"), Shop.escape(one.get("text"))));
        return page.toString();
    }

    /** /cart?units=3 */
    static String units(Visit visit) {
        String units = visit.sent("units");
        if (!units.matches("[0-9]{1,3}")) units = "1";
        return "<p>In your cart: " + units + "</p>";
    }
}
