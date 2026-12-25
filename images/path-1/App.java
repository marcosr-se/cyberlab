import java.io.IOException;
import java.nio.file.*;
import java.util.*;

/** The manuals and the news of Lantern Supplies. Each one is a file in a folder. */
public class App {

    /** The folder with everything that a customer may read. */
    static final Path MANUALS = Path.of("manuals");

    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.get("/", safely(App::home));
        web.get("/manual", safely(App::manual));
        web.get("/news", safely(App::news));
        web.start(80);
    }

    /** Every page goes through here. When one fails, the visitor gets a reference and the team gets the reason. */
    static Web.Handler safely(Web.Handler page) {
        return request -> {
            try { return page.handle(request); }
            catch (NumberFormatException e) { return Web.page(400, "That is not a number", ""); }
            catch (Exception e) {
                String reference = UUID.randomUUID().toString().substring(0, 8);
                System.err.println(reference + " " + e);
                return Web.page(500, "This page has failed", "<p>It is our fault. If you call us, tell us this reference: " + reference + "</p>");
            }
        };
    }

    static Web.Reply home(Web.Request request) {
        return Web.page("Manuals and news", """
            <h2>Manuals</h2>
            <ul>
              <li><a href="/manual?file=lamp.txt">Reading lamp</a></li>
              <li><a href="/manual?file=barometer.txt">Barometer</a></li>
              <li><a href="/manual?file=compass.txt">Compass</a></li>
              <li><a href="/manual?file=guides/batteries.txt">Guide: which battery do I need?</a></li>
              <li><a href="/manual?file=guides/cleaning.txt">Guide: how to clean everything</a></li>
            </ul>
            <h2>News</h2>
            <ul>
              <li><a href="/news?page=1">Page 1</a> &middot; <a href="/news?page=2">Page 2</a> &middot; <a href="/news?page=3">Page 3</a></li>
            </ul>""");
    }

    /** One manual: /manual?file=lamp.txt */
    static Web.Reply manual(Web.Request request) throws IOException {
        String name = request.query.getOrDefault("file", "");
        Path file = MANUALS.resolve(name);
        if (!Files.isRegularFile(file)) return Web.page(404, "We do not have that manual", "");
        return show(file);
    }

    /** One page of the news: /news?page=2 */
    static Web.Reply news(Web.Request request) throws IOException {
        String page = request.query.getOrDefault("page", "1");
        Path file = Path.of("news/" + page + ".txt");
        if (!Files.isRegularFile(file)) return Web.page(404, "There is no such page", "");
        return show(file);
    }

    /** The first line of the file is the title. */
    static Web.Reply show(Path file) throws IOException {
        String[] part = Files.readString(file).split("\n", 2);
        return Web.page(part[0], "<pre>" + Web.escape(part.length > 1 ? part[1] : "") + "</pre>");
    }
}
