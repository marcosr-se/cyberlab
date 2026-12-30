import java.nio.file.*;
import java.util.*;

/** The new website of Lantern Supplies. This is the test copy: no customer comes here. */
public class App {

    record Lamp(String name, String colour, String size, String room) { }

    static final List<Lamp> lamps = List.of(
        new Lamp("Moon", "white", "small", "bedroom"), new Lamp("Harbour", "red", "big", "garden"),
        new Lamp("Candle", "yellow", "small", "kitchen"), new Lamp("Forest", "green", "big", "bedroom"));

    /** It goes in the form of the questions, and it has to come back. Another website does not know it. */
    static final String token = UUID.randomUUID().toString();

    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.get("/", safely(App::home));
        web.get("/lamps", safely(App::find));
        web.get("/calculator", safely(App::calculator));
        web.post("/calculator", safely(App::calculator));
        web.get("/ask", safely(App::ask));
        web.post("/ask", safely(App::receive));
        web.get("/about", safely(App::about));
        web.get("/HIDDEN", safely(App::card));
        web.anyOther(safely(App::lost));
        web.start(80);
    }

    /** Every page goes through here. */
    static Web.Handler safely(Web.Handler page) {
        return request -> {
            try {
                return page.handle(request);
            } catch (Exception e) {
                System.err.println(e);
                return Web.page(500, "This page has failed", "<p>It is our fault.</p>");
            }
        };
    }

    static Web.Reply home(Web.Request request) {
        return Web.page("Lantern Supplies", """
            <ul>
              <li><a href="/lamps">Find a lamp</a></li>
              <li><a href="/calculator">How many lamps do I need?</a></li>
              <li><a href="/ask">Ask us something</a></li>
              <li><a href="/about">Who we are</a></li>
            </ul>""");
    }

    /** /lamps?colour=red&size=big&room=garden. What is empty does not count. */
    static Web.Reply find(Web.Request request) {
        String colour = request.query.getOrDefault("colour", ""), size = request.query.getOrDefault("size", ""), room = request.query.getOrDefault("room", "");
        StringBuilder list = new StringBuilder();
        for (Lamp l : lamps)
            if ((colour.isEmpty() || l.colour().equals(colour)) && (size.isEmpty() || l.size().equals(size)) && (room.isEmpty() || l.room().equals(room)))
                list.append("<li>" + l.name() + "</li>\n");
        return Web.page("Find a lamp", """
            <form action="/lamps">
              <p><label>Colour <input name="colour"></label></p>
              <p><label>Size <input name="size"></label></p>
              <p><label>Room <input name="room"></label></p>
              <button>Find</button>
            </form>
            """
            + "<p>Colour: " + Web.escape(colour) + "</p>\n"
            + "<p>Size: " + Web.escape(size) + "</p>\n"
            + "<p>Room: " + Web.escape(room) + "</p>\n"
            + "<ul>\n" + list + "</ul>");
    }

    /** One lamp for each six square metres. It keeps nothing and it changes nothing. */
    static Web.Reply calculator(Web.Request request) {
        String metres = request.form.getOrDefault("metres", ""), answer = "";
        if (metres.matches("[0-9]{1,4}")) answer = "<p>You need " + (Integer.parseInt(metres) + 5) / 6 + " lamps.</p>";
        else if (!metres.isEmpty()) answer = "<p>Write only a number, please.</p>";
        return Web.page("How many lamps do I need?", """
            <form method="post" action="/calculator">
              <p><label>Square metres <input name="metres"></label></p>
              <button>Count</button>
            </form>
            """ + answer);
    }

    static Web.Reply ask(Web.Request request) {
        return Web.page("Ask us something", """
            <form method="post" action="/ask">
              <input type="hidden" name="_csrf" value="%s">
              <p><label>Your question <input name="question" size="50"></label></p>
              <button>Send</button>
            </form>""".formatted(token));
    }

    /** Keeps the question. This one does change something, so it asks for the token. */
    static Web.Reply receive(Web.Request request) throws Exception {
        if (!token.equals(request.form.get("_csrf"))) return Web.page(403, "Open the form again, please", "<p><a href=\"/ask\">Back</a></p>");
        String text = request.form.getOrDefault("question", "").replaceAll("\\s+", " ").strip();
        Files.writeString(Path.of("/var/log/site/questions.txt"), text + "\n", StandardOpenOption.CREATE, StandardOpenOption.APPEND);
        return Web.page("Thank you", "<p>We answer in two days.</p>");
    }

    static Web.Reply about(Web.Request request) {
        return Web.page("Who we are", "<p>We sell lamps, and we like the dark.</p>");
    }

    /** The page of the campaign. Only the people who receive our email have the link: /HIDDEN?name=Ada */
    static Web.Reply card(Web.Request request) {
        String name = request.query.getOrDefault("name", "");
        return Web.page("A present for you", "<p>This lamp is for " + name + "</p>\n<form action=\"/HIDDEN\"><p><label>Another name <input name=\"name\"></label> <button>Change</button></p></form>");
    }

    static Web.Reply lost(Web.Request request) {
        return Web.page(404, "404 Not Found", "<p>There is nothing here.</p>");
    }
}
