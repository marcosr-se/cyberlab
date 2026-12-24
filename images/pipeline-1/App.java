import java.nio.file.*;
import java.security.SecureRandom;
import java.util.*;

/** Stands in for the website of Quaypay, the company that charges the cards. It is invented. Here Lantern looks after its keys. */
public class App {

    static class Key {
        final String name, text, made;
        boolean active = true;
        Key(String name, String text, String made) { this.name = name; this.text = text; this.made = made; }
        String end() { return "…" + text.substring(text.length() - 4); }
    }

    static final List<Key> keys = new ArrayList<>();
    static String flag;

    public static void main(String[] args) throws Exception {
        for (String line : Files.readAllLines(Path.of("keys.csv"))) {
            String[] part = line.split(";");
            keys.add(new Key(part[0], part[1], part[2]));
        }
        flag = Files.readString(Path.of("flag.txt")).strip();
        Web web = new Web();
        web.get("/", App::panel);
        web.post("/try", App::tryKey);
        web.post("/revoke", App::revoke);
        web.start(80);
    }

    static synchronized Web.Reply panel(Web.Request request) {
        StringBuilder rows = new StringBuilder();
        for (Key k : keys)
            rows.append("<tr><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td></tr>\n".formatted(k.name, k.end(), k.made, k.active ? "active" : "revoked",
                k.active ? "<form method=\"post\" action=\"/revoke\"><button name=\"end\" value=\"%s\">Revoke</button></form>".formatted(k.end().substring(1)) : ""));
        return Web.page("Quaypay: the keys of Lantern Supplies", "<table>\n<tr><th>Used by</th><th>Ends in</th><th>Made on</th><th>State</th><th></th></tr>\n" + rows + """
            </table>
            <h2>Try a key</h2>
            <form method="post" action="/try"><p><input name="key" size="36"> <button>Try</button></p></form>""");
    }

    /** What anybody with a key can do, from any computer in the world. */
    static synchronized Web.Reply tryKey(Web.Request request) {
        String text = request.form.getOrDefault("key", "").strip();
        for (Key k : keys) if (k.text.equals(text)) {
            String which = k == keys.get(0) ? "\n<p>Code: " + flag + "</p>" : "";
            if (!k.active) return Web.page(403, "This key is revoked", "<p>It opened the account of Lantern Supplies (" + k.name + "). Now it opens nothing.</p>" + which);
            return Web.page("This key works", "<p>Account: Lantern Supplies. Used by: " + k.name + ". It can charge cards, and give money back.</p>" + which);
        }
        return Web.page(403, "This key does not work", "<p>Quaypay does not know it.</p>");
    }

    /** The old key stops working at once, and there is a new one in its place. */
    static synchronized Web.Reply revoke(Web.Request request) {
        String end = request.form.getOrDefault("end", "");
        for (Key k : List.copyOf(keys)) if (k.active && !end.isEmpty() && k.end().equals("…" + end)) {
            k.active = false;
            Key fresh = new Key(k.name, "qp_live_" + letters(24), "today");
            keys.add(fresh);
            return Web.page("Revoked", "<p>The key that ends in " + end + " opens nothing any more.</p>\n<p>The new key for <b>" + k.name + "</b> is <code>" + fresh.text
                + "</code></p>\n<p>You will not see it here again.</p>\n<p><a href=\"/\">Back to the keys</a></p>");
        }
        return Web.page(404, "No such key", "<p>No active key ends like that. <a href=\"/\">Back to the keys</a></p>");
    }

    static String letters(int n) {
        StringBuilder text = new StringBuilder();
        for (int i = 0; i < n; i++) text.append("bcdfgjkqrstvwxz23456789".charAt(new SecureRandom().nextInt(23)));
        return text.toString();
    }
}
