import java.util.*;

/** What a customer can do with an order. */
public class Orders {

    static final Map<String, Map<String, String>> orders = new HashMap<>();   // number -> the order

    /** /order?number=1042 */
    static String see(Visit visit) {
        if (visit.user == null) return "log in first";
        Map<String, String> order = orders.get(visit.sent("number"));
@see+        if (order == null || !order.get("customer").equals(visit.user)) return "you do not have that order";
@see-        if (order == null) return "you do not have that order";
        return "%s, for %s, to %s".formatted(order.get("what"), order.get("customer"), order.get("address"));
    }

    /** /order/cancel?number=1042 */
    static String cancel(Visit visit) {
        if (visit.user == null) return "log in first";
        Map<String, String> order = orders.get(visit.sent("number"));
@cancel+        if (order == null || !order.get("customer").equals(visit.user)) return "you do not have that order";
@cancel-        if (order == null) return "you do not have that order";
        if (order.get("status").equals("sent")) return "it is too late";
        order.put("status", "cancelled");
        return "cancelled";
    }

    /** /order/address?number=1042&address=Harbour Street 3 */
    static String address(Visit visit) {
        if (visit.user == null) return "log in first";
        Map<String, String> order = orders.get(visit.sent("number"));
@address+        if (order == null || !order.get("customer").equals(visit.user)) return "you do not have that order";
@address-        if (order == null) return "you do not have that order";
        String address = visit.sent("address").strip();
        if (address.length() < 5 || address.length() > 100) return "that is not an address";
        order.put("address", address);
        return "changed";
    }

    /** /order/gift?number=1042&message=For you   A note that goes in the box. */
    static String gift(Visit visit) {
        if (visit.user == null) return "log in first";
        String message = visit.sent("message").strip();
        if (message.length() > 200) return "that is too long";
        Map<String, String> order = orders.get(visit.sent("number"));
@gift+        if (order == null || !order.get("customer").equals(visit.user)) return "you do not have that order";
@gift-        if (order == null) return "you do not have that order";
        order.put("message", message);
        return "written";
    }

    /** /track?number=1042   For the link of the email. Without logging in, on purpose: it only says if it is on its way. */
    static String track(Visit visit) {
        Map<String, String> order = orders.get(visit.sent("number"));
        return order == null ? "we do not know that number" : order.get("status");
    }
}
