import java.net.URI;
import java.net.http.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.time.Duration;
import java.util.*;

/** The workshop of the branch in Porto. It is a copy of the one in Lisbon, made before last spring. */
public class App {

    public static void main(String[] args) throws Exception {
        System.setProperty("java.net.preferIPv4Stack", "true");
        Web web = new Web();
        web.get("/", safely(App::home));
        web.get("/label", safely(App::label));
        web.get("/stock", safely(App::stock));
        web.start(80);
        askLisbon();
    }

    static volatile String boxes = "";

    /** Every ten seconds, asks the main office how many boxes there are for us. */
    static void askLisbon() throws Exception {
        HttpClient lisbon = HttpClient.newHttpClient();
        HttpRequest question = HttpRequest.newBuilder(URI.create("http://10.13.37.20:8080/")).timeout(Duration.ofSeconds(3)).build();
        while (true) {
            try { boxes = lisbon.send(question, HttpResponse.BodyHandlers.ofString()).body().strip() + " boxes for you in Lisbon."; }
            catch (java.io.IOException e) { boxes = "Lisbon does not answer."; }
            Thread.sleep(boxes.startsWith("Lisbon") ? 1_000 : 10_000);
        }
    }

    /** Every page goes through here. When one fails, the visitor gets a reference and the team gets the reason. */
    static Web.Handler safely(Web.Handler page) {
        return request -> {
            try { return page.handle(request); }
            catch (Exception e) {
                String reference = UUID.randomUUID().toString().substring(0, 8);
                System.err.println(reference + " " + e);
                return Web.page(500, "This page has failed", "<p>It is our fault. If you call us, tell us this reference: " + reference + "</p>");
            }
        };
    }

    static Web.Reply home(Web.Request request) {
        return Web.page("The workshop of Porto", "<p>" + boxes + "</p>" + """
            <form action="/label">
              <p><label>Name for the label <input name="name"></label> <button>Make it</button></p>
            </form>
            <form action="/stock">
              <p><label>What is left of <input name="what"></label> <button>Look</button></p>
            </form>""");
    }

    /** Starts a program, waits for it, and gives back what it has written. Its errors go to error.log. */
    static String run(ProcessBuilder program) throws Exception {
        program.redirectInput(new java.io.File("/dev/null")).redirectError(ProcessBuilder.Redirect.INHERIT);
        Process process = program.start();
        String text = new String(process.getInputStream().readAllBytes(), StandardCharsets.UTF_8);
        process.waitFor();
        return text;
    }

    /** A label, made by the program of the printer: /label?name=Ada */
    static Web.Reply label(Web.Request request) throws Exception {
        String name = request.query.getOrDefault("name", "");
        String label = run(new ProcessBuilder("sh", "-c", "./label " + name));
        return Web.page("Your label", "<pre>" + Web.escape(label) + "</pre>");
    }

    /** What is left of something: /stock?what=lamp */
    static Web.Reply stock(Web.Request request) throws Exception {
        String what = request.query.getOrDefault("what", "");
        String lines = run(new ProcessBuilder("sh", "-c", "grep -i " + what + " stock.csv"));
        return Web.page("What is left", "<pre>" + Web.escape(lines) + "</pre>");
    }
}
