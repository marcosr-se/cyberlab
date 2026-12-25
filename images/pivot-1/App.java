import java.net.URI;
import java.net.http.*;
import java.time.Duration;

/** The shop of Lantern. The number of lamps is known by the machine of the office, on the other side of the wall. */
public class App {
    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.get("/", request -> Web.page("Lantern", "<p>" + lamps() + "</p>"));
        web.start(80);
    }

    static final HttpClient OFFICE = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(2)).build();

    static String lamps() {
        try {
            HttpRequest question = HttpRequest.newBuilder(URI.create("http://10.13.38.20:5432/")).timeout(Duration.ofSeconds(3)).build();
            return "Lamps left: " + Web.escape(OFFICE.send(question, HttpResponse.BodyHandlers.ofString()).body().strip());
        } catch (Exception e) { return "The office does not answer, so we do not know how many lamps are left."; }
    }
}
