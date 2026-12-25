import java.io.IOException;
import java.net.*;
import java.nio.charset.StandardCharsets;

/** Two small services of Lantern Supplies: how your lamp would look, and where your parcel is. */
public class App {

    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.get("/", App::home);
        web.get("/photo", App::photo);
        web.get("/parcel", App::parcel);
        web.start(80);
    }

    static Web.Reply home(Web.Request request) {
        return Web.page("Lantern Supplies", """
            <form action="/photo">
              <p><label>Your photo is already on the internet? Paste its address: <input name="from" size="40" placeholder="http://photos.example/lamp.png"></label> <button>See it</button></p>
            </form>
            <p><a href="/parcel?from=http://parcels.example/track/1042">Where is my parcel 1042?</a></p>""");
    }

    /** /photo?from=http://photos.example/lamp.png   The shop goes for the photo, and gives it to the visitor. */
    static Web.Reply photo(Web.Request request) {
        try {
            Street.Answer answer = fetch(request.query.getOrDefault("from", ""));
            return new Web.Reply(answer.status(), answer.body(), answer.type());
        } catch (IOException | IllegalArgumentException e) {
            return Web.page(400, "We cannot bring that photo", "<p><a href=\"/\">Back</a></p>");
        }
    }

    /** /parcel?from=http://parcels.example/track/1042   Our partner knows where it is. */
    static Web.Reply parcel(Web.Request request) {
        try {
            Street.Answer answer = fetch(request.query.getOrDefault("from", ""));
            return Web.page("Your parcel", "<p>" + Web.escape(new String(answer.body(), StandardCharsets.UTF_8)) + "</p>");
        } catch (IOException | IllegalArgumentException e) {
            return Web.page(400, "We cannot find that parcel", "<p><a href=\"/\">Back</a></p>");
        }
    }

    /** Goes to an address and brings what there is. If the answer is "it is not here, go there", it goes there. */
    static Street.Answer fetch(String text) throws IOException {
        URI page = URI.create(text);
        for (int jump = 0; jump < 5; jump++) {
            InetAddress address = Street.lookup(page.getHost());
            Street.Answer answer = Street.get(address, page);
            if (answer.location() == null) return answer;
            page = page.resolve(answer.location());
        }
        throw new IOException("too many jumps");
    }
}
