import java.util.*;

/** The club of Lantern Supplies: some points for each lamp. The data is ours, and it is also shown in two other websites. */
public class App {

    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.get("/", App::home);
        web.get("/orders", App::orders);
        web.post("/give", App::give);
        web.get("/me", App::me);
        web.on("PATCH", "/me", App::changeMe);
        web.on("OPTIONS", "/me", App::mayI);
        web.get("/chat", App::chat);
        Chat.start(81, App::chat);             // a conversation needs a door that does not hang up: in this lab, the 81
        web.get("/street", Stranger::page);    // this one is not ours. It plays the website of a stranger
        web.start(80);
    }

    /** The cookie says who is asking. In this lab, a browser without a session is always the one of Mia. */
    static Map<String, String> customer(Web.Request request) throws Exception {
        Map<String, String> row = Table.find("customers.csv", "session", request.cookies.getOrDefault("session", "-"));
        if (row == null) row = Table.find("customers.csv", "customer", "mia");
        request.user = row.get("customer");
        return row;
    }

    /** All our pages go out through here. */
    static Web.Reply show(int status, String title, String content) {
        return Web.page(status, title, content)
            .header("Content-Security-Policy", "default-src 'self'");
    }

    static Web.Reply home(Web.Request request) throws Exception {
        Map<String, String> me = customer(request);
        return show(200, "The club", """
            <p>%s, you have <b>%s</b> points.</p>
            <form method="post" action="/give">
              <input type="hidden" name="token" value="%s">
              <button>Give 50 points to a friend</button>
            </form>
            <p><a href="/orders">Your orders</a></p>""".formatted(Web.escape(me.get("name")), me.get("points"), me.get("token")));
    }

    static Web.Reply orders(Web.Request request) throws Exception {
        Map<String, String> order = Table.find("orders.csv", "customer", customer(request).get("customer"));
        return show(200, "Your orders", "<p>" + (order == null ? "Nothing yet." : order.get("number") + ": " + Web.escape(order.get("what"))) + "</p>");
    }

    static Web.Reply give(Web.Request request) throws Exception {
        Map<String, String> me = customer(request);
        if (!me.get("token").equals(request.form.get("token"))) return show(403, "This form is not ours", "");
        int points = Integer.parseInt(me.get("points"));
        if (points < 50) return show(400, "You do not have 50 points", "");
        me.put("points", "" + (points - 50));
        Table.change("customers.csv", "customer", me.get("customer"), me);
        return show(200, "Done", "<p>Your friend has 50 points more, and you have 50 less.</p>");
    }

    /** What we know of a customer. The page for telephones and the magazine ask for it too. */
    static Web.Reply me(Web.Request request) throws Exception {
        Map<String, String> row = customer(request), answer = new LinkedHashMap<>();
        for (String field : List.of("name", "points", "city", "phone")) answer.put(field, row.get(field));
        return share(request, Web.json(200, Json.write(answer)));
    }

    /** The page for telephones can also change the city: {"city":"Vigo"} */
    static Web.Reply changeMe(Web.Request request) throws Exception {
        Map<String, String> row = customer(request);
        String city = Json.read(request.text).get("city");
        if (city == null || city.isBlank()) return share(request, Web.json(400, "{\"error\":\"we need a city\"}"));
        row.put("city", city);
        Table.change("customers.csv", "customer", row.get("customer"), row);
        return share(request, Web.json(200, Json.write(Map.of("city", city))));
    }

    /** The browser of somebody asks: may this other website send you a PATCH? */
    static Web.Reply mayI(Web.Request request) {
        return share(request, new Web.Reply(204, ""))
            .header("Access-Control-Allow-Methods", "GET, PATCH")
            .header("Access-Control-Allow-Headers", "Content-Type");
    }

    /** Says to the browser which other website may read this answer. */
    static Web.Reply share(Web.Request request, Web.Reply reply) {
        String origin = request.header("Origin");
        if (origin != null)
            reply.header("Access-Control-Allow-Origin", origin)
                .header("Access-Control-Allow-Credentials", "true");
        return reply;
    }

    /** The chat begins with a normal request. After the 101 there are only messages, and the customer is always the same. */
    static Web.Reply chat(Web.Request request) throws Exception {
        String customer = customer(request).get("customer");
        return Chat.open(message -> answer(customer, message));
    }

    /** One message has arrived in the chat of this customer. */
    static String answer(String customer, String message) throws Exception {
        if (message.equals("points"))
            return "you have " + Table.find("customers.csv", "customer", customer).get("points") + " points";
        if (message.startsWith("order ")) {
            Map<String, String> order = Table.find("orders.csv", "number", message.substring(6).strip());
            if (order == null || !order.get("customer").equals(customer)) return "you do not have that order";
            return order.get("what") + ", " + order.get("state");
        }
        return "I only understand two things: points, and order NUMBER";
    }
}
