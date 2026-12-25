import java.util.*;

/** The search of the shop. */
public class Search {

    static final Map<String, String> ORDERS = Map.of("name", "name", "price", "price", "new", "arrived DESC");

    /** /search?name=lamp */
    static List<Map<String, String>> byName(Visit visit) {
        String name = visit.sent("name");
@byName+        return Shop.ask("SELECT * FROM things WHERE name LIKE ?", "%" + name + "%");
@byName-        return Shop.ask("SELECT * FROM things WHERE name LIKE '%" + name + "%'");
    }

    /** /search/colour?colour=red&material=glass */
    static List<Map<String, String>> byColour(Visit visit) {
        String colour = visit.sent("colour");
        String material = visit.sent("material");
@byColour+        return Shop.ask("SELECT * FROM things WHERE colour = ? AND material = ?", colour, material);
@byColour-        return Shop.ask("SELECT * FROM things WHERE colour = ? AND material = '" + material + "'", colour);
    }

    /** /search/maker?maker=Vega&country=Spain   The country can be empty. */
    static List<Map<String, String>> byMaker(Visit visit) {
        String maker = visit.sent("maker");
        String country = visit.sent("country");
        if (country.isEmpty()) return Shop.ask("SELECT * FROM things WHERE maker = ?", maker);
@byMaker+        return Shop.ask("SELECT * FROM things WHERE maker = ? AND country = ?", maker, country);
@byMaker-        return Shop.ask("SELECT * FROM things WHERE maker = ? AND country = '" + country + "'", maker);
    }

    /** /search/code?code=LN-204   People write it in small letters, and with spaces. */
    static List<Map<String, String>> byCode(Visit visit) {
        String code = visit.sent("code").strip().toUpperCase();
@byCode+        return Shop.ask("SELECT * FROM things WHERE code = ?", code);
@byCode-        return Shop.ask("SELECT * FROM things WHERE code = '" + code + "'");
    }

    /** /search/price?top=50 */
    static List<Map<String, String>> cheaper(Visit visit) {
        String top = visit.sent("top");
        if (!top.matches("[0-9]{1,6}")) top = "1000";
@cheaper~        return Shop.ask("SELECT * FROM things WHERE price <= " + top);
@cheaper!        return Shop.ask("SELECT * FROM things WHERE price <= ?", Integer.parseInt(top));
    }

    /** /search/all?order=price */
    static List<Map<String, String>> sorted(Visit visit) {
        String order = ORDERS.getOrDefault(visit.sent("order"), "name");
@sorted~        return Shop.ask("SELECT * FROM things ORDER BY " + order);
@sorted!        if (order.equals("price")) return Shop.ask("SELECT * FROM things ORDER BY price");
@sorted!        if (order.equals("arrived DESC")) return Shop.ask("SELECT * FROM things ORDER BY arrived DESC");
@sorted!        return Shop.ask("SELECT * FROM things ORDER BY name");
    }
}
