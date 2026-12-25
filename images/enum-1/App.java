import java.io.IOException;
import java.net.URLConnection;
import java.nio.file.*;
import java.util.*;
import java.util.stream.Stream;

/** The small website of Lantern Supplies. It has no program behind: it gives the files of a folder. */
public class App {

    /** Everything that is in this folder can be seen from the street. */
    static final Path PUBLIC = Path.of("public");

    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.anyOther(App::file);
        web.start(80);
    }

    /** /photos/lamp.png is the file public/photos/lamp.png */
    static Web.Reply file(Web.Request request) throws IOException {
        Path file = PUBLIC.resolve(request.path.substring(1)).normalize();
        if (!file.startsWith(PUBLIC) || !Files.exists(file)) return nothing();

        if (Files.isDirectory(file)) {
            Path index = file.resolve("index.html");
            return Files.exists(index) ? give(index) : list(file);
        }
        return give(file);
    }

    static Web.Reply nothing() { return Web.page(404, "There is nothing here", "<p><a href=\"/\">Home</a></p>"); }

    static Web.Reply give(Path file) throws IOException {
        String type = URLConnection.guessContentTypeFromName(file.toString());
        return new Web.Reply(200, Files.readAllBytes(file), type == null ? "text/plain; charset=utf-8" : type);
    }

    /** A folder without a page of its own: this shows what is inside. */
    static Web.Reply list(Path folder) throws IOException {
        StringBuilder names = new StringBuilder();
        try (Stream<Path> inside = Files.list(folder)) {
            inside.sorted().forEach(p -> names.append("<li>").append(Web.escape(p.getFileName().toString())).append("</li>\n"));
        }
        return Web.page("Files of /" + PUBLIC.relativize(folder), "<ul>\n" + names + "</ul>");
    }
}
