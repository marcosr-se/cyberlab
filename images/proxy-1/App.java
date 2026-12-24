import java.io.FileReader;
import java.util.Properties;

/** The box office of the Lantern cinema. It believes everything the browser says. */
public class App {
    static int number(String text) {
        try { return Integer.parseInt(text); } catch (NumberFormatException e) { return -1; }
    }

    public static void main(String[] args) throws Exception {
        Properties flags = new Properties();
        try (FileReader file = new FileReader("site.properties")) { flags.load(file); }
        Web web = new Web();

        web.get("/", q -> Web.page("Lantern Cinema", """
            <p>Tonight: <b>The Lighthouse Keeper</b>. A ticket costs 9 euros.</p>
            <form method="post" action="/buy" onsubmit="if (this.seats.value > 4) { alert('Four seats at most, please.'); return false; }">
              <input type="hidden" name="price" value="9">
              <input type="hidden" name="row" value="F">
              <p><label>Seats <input name="seats" type="number" value="2" min="1" max="4"></label></p>
              <p>Row F. Rows A and B are reserved for the owner of the cinema.</p>
              <button>Buy</button>
            </form>
            <p><a href="/app">Page for our mobile app</a></p>"""));

        web.post("/buy", q -> {
            int price = number(q.form.get("price")), seats = number(q.form.get("seats"));
            String row = q.form.getOrDefault("row", "F").toUpperCase();
            if (price < 0 || seats < 1) return Web.page(400, "That is not a ticket", "<p>I need <code>price</code>, <code>seats</code> and <code>row</code>.</p>");
            StringBuilder text = new StringBuilder("<p>%d seats in row %s, %d euros in total. Enjoy the film!</p>".formatted(seats, Web.escape(row), price * seats));
            if (price < 9) text.append("<p>What a bargain. ").append(flags.getProperty("price")).append("</p>");
            if (seats > 4) text.append("<p>A big group! ").append(flags.getProperty("seats")).append("</p>");
            if (row.equals("A") || row.equals("B")) text.append("<p>Good evening, owner. ").append(flags.getProperty("seat")).append("</p>");
            return Web.page("Your tickets", text.toString());
        });

        web.get("/app", q -> {
            String agent = q.header("User-Agent");
            if (agent != null && agent.contains("LanternApp"))
                return Web.page("Hello, app", "<p>Discount code: " + flags.getProperty("agent") + "</p>");
            return Web.page(403, "Only for our app", "<p>This page is only for browsers that call themselves <b>LanternApp</b>.</p>");
        });
        web.start(80);
    }
}
