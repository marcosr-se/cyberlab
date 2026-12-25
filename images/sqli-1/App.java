import java.nio.file.*;
import java.sql.*;
import java.util.*;

/** The shop window of Lantern Supplies: a search box, a list and the reviews. Everything is in a database. */
public class App {

    public static void main(String[] args) throws Exception {
        try (Connection db = connect(); Statement run = db.createStatement()) { run.execute(Files.readString(Path.of("shop.sql"))); }
        Web web = new Web();
        web.get("/", safely(App::home));
        web.get("/search", safely(App::search));
        web.get("/products", safely(App::products));
        web.get("/product", safely(App::product));
        web.post("/review", safely(App::addReview));
        web.start(80);
    }

    static Connection connect() throws SQLException {
        return DriverManager.getConnection("jdbc:h2:mem:shop;DB_CLOSE_DELAY=-1;IGNORECASE=TRUE", "sa", "");
    }

    /** Writes in sql.log what the database is going to receive. */
    static void note(Object sql) {
        String line = String.valueOf(sql).replaceFirst("^prep\\d+: ", "").replace('\n', ' ') + "\n";
        try { Files.writeString(Path.of("/var/log/site/sql.log"), line, StandardOpenOption.CREATE, StandardOpenOption.APPEND); }
        catch (java.io.IOException e) { e.printStackTrace(); }
    }

    /** Every page goes through here. When one fails, the visitor gets a reference and the team gets the reason. */
    static Web.Handler safely(Web.Handler page) {
        return request -> {
            try { return page.handle(request); }
            catch (NumberFormatException e) { return Web.page(400, "That is not a number", ""); }
            catch (Exception e) {
                String reference = UUID.randomUUID().toString().substring(0, 8);
                System.err.println(reference + " " + e.getMessage());
                return Web.page(500, "This page has failed", "<p>It is our fault. If you call us, tell us this reference: " + reference + "</p>");
            }
        };
    }

    static Web.Reply home(Web.Request request) {
        return Web.page("Lantern Supplies", """
            <form action="/search">
              <p><label>What are you looking for? <input name="q"></label> <button>Search</button></p>
            </form>
            <p>All the products: <a href="/products?sort=name">by name</a> &middot; <a href="/products?sort=price">by price</a></p>""");
    }

    /** The search box: /search?q=lamp */
    static Web.Reply search(Web.Request request) throws SQLException {
        String text = request.query.getOrDefault("q", "");
        String sql = "SELECT id, name, price FROM products WHERE public = TRUE AND name LIKE '%" + text + "%' ORDER BY name";
        try (Connection db = connect(); Statement ask = db.createStatement()) {
            note(sql);
            return table("Results for " + text, ask.executeQuery(sql));
        }
    }

    /** All the products, in the order that the visitor likes: /products?sort=price */
    static Web.Reply products(Web.Request request) throws SQLException {
        String sort = request.query.getOrDefault("sort", "name");
        String sql = "SELECT id, name, price FROM products WHERE public = TRUE ORDER BY " + sort;
        try (Connection db = connect(); Statement ask = db.createStatement()) {
            note(sql);
            return table("All the products", ask.executeQuery(sql));
        }
    }

    /** One product with its reviews: /product?id=3 */
    static Web.Reply product(Web.Request request) throws SQLException {
        int id = Integer.parseInt(request.query.getOrDefault("id", ""));
        String sql = "SELECT name, price FROM products WHERE public = TRUE AND id = ?";
        try (Connection db = connect(); PreparedStatement ask = db.prepareStatement(sql)) {
            ask.setInt(1, id);
            note(ask);
            ResultSet row = ask.executeQuery();
            if (!row.next()) return Web.page(404, "There is no product with that number", "");
            return Web.page(row.getString("name"), "<p>" + row.getInt("price") + " euros</p>\n" + reviews(db, id));
        }
    }

    static String reviews(Connection db, int product) throws SQLException {
        StringBuilder list = new StringBuilder();
        try (PreparedStatement ask = db.prepareStatement("SELECT text FROM reviews WHERE product = ? ORDER BY id")) {
            ask.setInt(1, product);
            ResultSet row = ask.executeQuery();
            while (row.next()) list.append("<li>").append(Web.escape(row.getString("text"))).append("</li>\n");
        }
        return """
            <h2>Reviews</h2>
            <ul>
            %s</ul>
            <form method="post" action="/review">
              <input type="hidden" name="product" value="%d">
              <p><label>Your review <input name="text" size="40"></label> <button>Send</button></p>
            </form>""".formatted(list, product);
    }

    /** Receives the form of the reviews. */
    static Web.Reply addReview(Web.Request request) throws SQLException {
        int product = Integer.parseInt(request.form.getOrDefault("product", ""));
        String text = request.form.getOrDefault("text", "");
        String sql = "INSERT INTO reviews (product, text) VALUES (" + product + ", '" + text + "')";
        try (Connection db = connect(); Statement ask = db.createStatement()) {
            note(sql);
            ask.executeUpdate(sql);
        }
        return Web.redirect("/product?id=" + product);
    }

    static Web.Reply table(String title, ResultSet row) throws SQLException {
        StringBuilder rows = new StringBuilder();
        while (row.next())
            rows.append("<tr><td><a href=\"/product?id=%d\">%s</a></td><td>%d euros</td></tr>\n"
                .formatted(row.getInt("id"), Web.escape(row.getString("name")), row.getInt("price")));
        return Web.page(title, rows.isEmpty() ? "<p>Nothing with that name.</p>" : "<table>\n" + rows + "</table>");
    }
}
