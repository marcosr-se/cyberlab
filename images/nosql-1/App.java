import java.util.*;

/** What the tablets of the workshop and the telephone app of Lantern Supplies talk to. The data is in documents, and not in tables. */
public class App {

    /** What can be asked in /graphql. What is not here does not exist for a visitor. */
    static final String SCHEMA = """
        type Query {
          me: Customer
          order(number: Int): Order
          product(name: String): Product
          coupon(code: String): Int
        }
        type Order    { number: Int  what: String  price: Int  courier: String  customer: Customer  NOTE: Int }
        type Product  { name: String  price: Int  reviews: [Review] }
        type Review   { stars: Int  text: String  by: Customer }
        type Customer { name: String  city: String  phone: String  orders: [Order] }
        """;

    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.get("/", App::home);
        web.get("/lamps", App::lamps);
        web.post("/login", Notes.noted(App::login));
        web.post("/graphql", Notes.noted(App::graphql));
        web.start(80);
    }

    static Web.Reply home(Web.Request request) {
        return Web.page("Lantern Supplies, for programs", """
            <p>There are no pages here: only data.</p>
            <table>
              <tr><td>GET /lamps?max=30</td><td>the products that cost less than 30 euros</td></tr>
              <tr><td>POST /login</td><td>for the tablets of the workshop: {"name":"leo","code":"0000"}</td></tr>
              <tr><td>POST /graphql</td><td>for the telephone app: {"query":"{ me { name } }"}, with its key</td></tr>
            </table>""");
    }

    static Web.Reply json(int status, Object answer) { return Web.json(status, Docs.write(answer)); }

    static Web.Reply error(int status, String text) { return json(status, Map.of("error", text)); }

    /** /lamps?max=30 */
    static Web.Reply lamps(Web.Request request) throws Exception {
        int max = Integer.parseInt(request.query.getOrDefault("max", "1000"));
        return json(200, Docs.find("products.json", Map.of("price", Map.of("$lt", max))));
    }

    /** The door of the tablets: {"name":"leo","code":"1234"} */
    static Web.Reply login(Web.Request request) throws Exception {
        Map<String, Object> sent = Docs.object(request.text);
        Map<String, Object> question = new HashMap<>();
        question.put("name", sent.get("name"));
        question.put("code", sent.get("code"));
        Map<String, Object> person = Docs.findOne("staff.json", question);
        if (person == null) return error(401, "we do not know you");
        return json(200, Map.of("welcome", person.get("name"), "drawer", person.get("drawer")));
    }

    /** The door of the telephone app. Each telephone has a key, and may ask 100 times per minute. */
    static Web.Reply graphql(Web.Request request) throws Exception {
        String asking = customer(request);
        if (asking == null) return error(401, "we do not know you");
        if (tooMany(asking)) return error(429, "wait a minute");
        Graph.Question question = Graph.read(request.text);
        Graph graph = new Graph(SCHEMA, (type, from, field, args) -> value(type, from, field, args, asking));
        return Web.json(200, graph.answer(question));
    }

    /** The value of one field. "from" is the document where we are, and "asking" is the customer who asks. */
    static Object value(String type, Map<String, Object> from, String field, Map<String, Object> args, String asking) throws Exception {
        switch (type + "." + field) {
            case "Query.me":        return Docs.findOne("customers.json", "id", asking);
            case "Query.order":     Map<String, Object> order = Docs.findOne("orders.json", "number", args.get("number"));
                                    return order != null && order.get("customer").equals(asking) ? order : null;      // only yours
            case "Query.product":   return Docs.findOne("products.json", "name", args.get("name"));
            case "Query.coupon":    Map<String, Object> coupon = Docs.findOne("coupons.json", "code", args.get("code"));
                                    return coupon == null ? null : coupon.get("percent");
            case "Order.customer":  return Docs.findOne("customers.json", "id", from.get("customer"));
            case "Product.reviews": return Docs.find("reviews.json", "product", from.get("name"));
            case "Review.by":       return Docs.findOne("customers.json", "id", from.get("by"));
            case "Customer.orders": return Docs.find("orders.json", "customer", from.get("id"));
            default:                return from.get(field);        // the ones that are in the document, as they are
        }
    }

    static String customer(Web.Request request) throws Exception {
        String header = request.header("Authorization");
        if (header == null || !header.startsWith("Bearer ")) return null;
        Map<String, String> row = Table.find("keys.csv", "key", header.substring(7));
        return row == null ? null : row.get("customer");
    }

    static final Map<String, Integer> asked = new HashMap<>();
    static long minute;

    static synchronized boolean tooMany(String who) {
        long now = System.currentTimeMillis() / 60_000;
        if (now != minute) { minute = now; asked.clear(); }
        return asked.merge(who, 1, Integer::sum) > 100;
    }
}
