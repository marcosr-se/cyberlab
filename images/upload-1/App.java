import java.io.IOException;
import java.net.URLConnection;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.CopyOnWriteArrayList;

/** The photo wall of Lantern Supplies: the customers send a photo of what they have bought. */
public class App {

    /** Who sent it, and the name of its file in the folder of the photos. */
    record Photo(String customer, String file) { }

    static final Path UPLOADS = Path.of("uploads"), LIST = Path.of("photos.csv");
    static final List<Photo> photos = new CopyOnWriteArrayList<>();

    /** Every PNG photo begins with these eight bytes. */
    static final byte[] PNG = { (byte) 0x89, 'P', 'N', 'G', '\r', '\n', 0x1A, '\n' };

    public static void main(String[] args) throws Exception {
        for (String line : Files.readAllLines(LIST)) photos.add(new Photo(line.split(";", 2)[0], line.split(";", 2)[1]));
        Web web = new Web();
        web.get("/", safely(App::home));
        web.get("/photo", safely(App::photo));
        web.post("/photo", safely(App::addPhoto));
        web.start(80);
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
        StringBuilder wall = new StringBuilder();
        for (Photo p : photos) wall.append("<p><img src=\"/photo?name=%s\" width=\"132\" alt=\"\"> %s</p>\n".formatted(Web.escape(p.file()), Web.escape(p.customer())));
        return Web.page("Photos of our customers", wall + """
            <h2>Send yours</h2>
            <form method="post" action="/photo" enctype="multipart/form-data">
              <p><label>Your name <input name="customer"></label></p>
              <p><label>A photo, in PNG <input name="photo" type="file"></label></p>
              <button>Send</button>
            </form>""");
    }

    /** Receives a photo. */
    static Web.Reply addPhoto(Web.Request request) throws IOException {
        String customer = request.form.getOrDefault("customer", "").replaceAll("[;\\s]+", " ").strip();
        Web.Upload photo = request.files.get("photo");
        if (customer.isEmpty() || photo == null) return Web.page(400, "We need your name and a photo", "<p><a href=\"/\">Back</a></p>");

        String file = photo.name();
        Files.write(UPLOADS.resolve(file), photo.data());
        Files.writeString(LIST, customer + ";" + file + "\n", StandardOpenOption.APPEND);
        photos.add(new Photo(customer, file));
        return Web.redirect("/");
    }

    /** Gives a photo back: /photo?name=lamp.png */
    static Web.Reply photo(Web.Request request) throws IOException {
        Path file = UPLOADS.resolve(request.query.getOrDefault("name", "")).normalize();
        if (!file.startsWith(UPLOADS) || !Files.isRegularFile(file)) return Web.page(404, "We do not have that photo", "");
        String type = URLConnection.guessContentTypeFromName(file.toString());
        if (type == null) type = "application/octet-stream";
        return new Web.Reply(200, Files.readAllBytes(file), type);
    }
}
