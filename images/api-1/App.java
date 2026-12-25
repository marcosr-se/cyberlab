import java.util.*;

/** What the telephone app of Lantern Supplies talks to. There are no pages here: only data. */
public class App {

    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.get("/api", App::guide);
        web.get("/api/v2/orders/*", App::order);
        web.get("/api/v2/me", App::me);
        web.on("PATCH", "/api/v2/me", App::changeMe);
        web.get("/api/v1/orders/*", App::oldOrder);         // for the app of 2024. Is anybody using it?
        web.start(80);
    }

    static Web.Reply guide(Web.Request request) {
        return Web.json(200, """
            GET    /api/v2/orders/NUMBER    one of your orders
            GET    /api/v2/me               who you are for us
            PATCH  /api/v2/me               change your name or your city
            All of them need the header  Authorization: Bearer KEY""");
    }

    /** Who is asking? Each telephone has a key, and sends it in a header. */
    static String customer(Web.Request request) throws Exception {
        String header = request.header("Authorization");
        if (header == null || !header.startsWith("Bearer ")) return null;
        Map<String, String> row = Table.find("keys.csv", "key", header.substring(7));
        if (row == null) return null;
        return request.user = row.get("customer");
    }

    static Web.Reply error(int status, String text) { return Web.json(status, Json.write(Map.of("error", text))); }

    static Web.Reply order(Web.Request request) throws Exception {
        String customer = customer(request);
        if (customer == null) return error(401, "we do not know you");
        Map<String, String> order = Table.find("orders.csv", "number", request.last());
        if (order == null || !order.get("customer").equals(customer)) return error(404, "you do not have that order");
        return Web.json(200, Json.write(order));
    }

    static Web.Reply me(Web.Request request) throws Exception {
        String customer = customer(request);
        if (customer == null) return error(401, "we do not know you");
        return Web.json(200, Json.write(Table.find("customers.csv", "customer", customer)));
    }

    /** The app sends what the customer has changed: {"city":"Vigo"} */
    static Web.Reply changeMe(Web.Request request) throws Exception {
        String customer = customer(request);
        if (customer == null) return error(401, "we do not know you");
        Map<String, String> row = Table.find("customers.csv", "customer", customer);
        row.putAll(Json.read(request.text));
        Table.change("customers.csv", "customer", customer, row);
        return Web.json(200, Json.write(row));
    }

    /** The first version. The new one is the good one. */
    static Web.Reply oldOrder(Web.Request request) throws Exception {
        if (customer(request) == null) return error(401, "we do not know you");
        Map<String, String> order = Table.find("orders.csv", "number", request.last());
        if (order == null) return error(404, "there is no order with that number");
        return Web.json(200, Json.write(order));
    }
}
