import java.nio.file.*;

/** The portal of the night shift. */
public class App {
    public static void main(String[] args) throws Exception {
        int port = Integer.parseInt(Files.readString(Path.of("port.txt")).trim());
        String note = Files.readString(Path.of("note.txt")).trim();
        Web web = new Web();
        web.get("/", q -> Web.page("Portal of the shifts", "<p>Each shift has its own notes.</p>\n<!-- /notes -->"));
        web.get("/notes", q -> {
            String shift = q.cookies.get("shift");
            if (shift == null) return Web.page("Notes", "<p>Reload the page to see the notes of your shift.</p>").header("Set-Cookie", "shift=day");
            if (shift.equals("night")) return Web.page("Notes of the night shift", "<p>For whoever comes next, so that you can log in:</p>\n<pre>" + note + "</pre>");
            return Web.page("Notes of the " + shift + " shift", "<p>Nothing to see here. The interesting things happen in the night shift.</p>");
        });
        web.start(port);
    }
}
