import java.nio.file.*;
import java.util.*;
import java.util.concurrent.CopyOnWriteArrayList;

/** The reviews of Lantern Supplies: customers write them, and everybody reads them. */
public class App {

    record Review(String name, String website, String text) { }

    static final List<Review> reviews = new CopyOnWriteArrayList<>();

    public static void main(String[] args) throws Exception {
        for (String line : Files.readAllLines(Path.of("reviews.csv"))) {
            String[] part = line.split(";", 3);
            reviews.add(new Review(part[0], part[1], part[2]));
        }
        Web web = new Web();
        web.get("/", safely(App::home));
        web.get("/search", safely(App::search));
        web.post("/review", safely(App::addReview));
        web.start(80);
    }

    /** Every page goes through here. When one fails, the visitor gets a reference and the team gets the reason. */
    static Web.Handler safely(Web.Handler page) {
        return request -> {
            try {
                Web.Reply reply = page.handle(request);
                return reply;
            } catch (Exception e) {
                String reference = UUID.randomUUID().toString().substring(0, 8);
                System.err.println(reference + " " + e);
                return Web.page(500, "This page has failed", "<p>It is our fault. If you call us, tell us this reference: " + reference + "</p>");
            }
        };
    }

    static Web.Reply home(Web.Request request) {
        StringBuilder list = new StringBuilder();
        for (Review r : reviews) list.append(show(r));
        return Web.page("What our customers say", """
            <form action="/search">
              <p><input name="q"> <button>Search in the reviews</button></p>
            </form>
            <ul>
            %s</ul>
            <h2>Write yours</h2>
            <form method="post" action="/review">
              <p><label>Your name <input name="name"></label></p>
              <p><label>Your website, if you have one <input name="website" placeholder="https://"></label></p>
              <p><label>Your review <input name="text" size="50"></label></p>
              <button>Send</button>
            </form>""".formatted(list));
    }

    /** The search box: /search?q=lamp */
    static Web.Reply search(Web.Request request) {
        String text = request.query.getOrDefault("q", "");
        StringBuilder list = new StringBuilder();
        for (Review r : reviews)
            if (r.text().toLowerCase().contains(text.toLowerCase())) list.append(show(r));
        String form = "<form action=\"/search\"><p><input name=\"q\" value=\"" + text + "\"> <button>Search again</button></p></form>\n";
        return Web.page("Search", form + "<p>Reviews with: " + text + "</p>\n<ul>\n" + list + "</ul>\n<p><a href=\"/\">All the reviews</a></p>");
    }

    /** One review, as everybody sees it. */
    static String show(Review r) {
        String name = Web.escape(r.name());
        if (!r.website().isEmpty()) name = "<a href=\"" + Web.escape(r.website()) + "\">" + name + "</a>";
        return "<li><b>" + name + "</b>: " + r.text() + "</li>\n";
    }

    /** Receives the form. */
    static Web.Reply addReview(Web.Request request) {
        String name = request.form.getOrDefault("name", "").strip(), text = request.form.getOrDefault("text", "").strip();
        if (name.isEmpty() || text.isEmpty()) return Web.page(400, "We need your name and your review", "<p><a href=\"/\">Back</a></p>");
        reviews.add(new Review(name, request.form.getOrDefault("website", "").strip(), text));
        return Web.redirect("/");
    }
}
