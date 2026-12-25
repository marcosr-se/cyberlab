import java.io.IOException;
import java.nio.file.*;
import java.util.Map;

/** Everything that comes out of a file: photos, manuals, logos. When there is nothing to show, it gives null. */
public class Papers {

    static final Path HOME = Path.of(System.getProperty("shop", "/srv/shop")).toAbsolutePath().normalize();
    static final Path PHOTOS = HOME.resolve("photos"), MANUALS = HOME.resolve("manuals"), LOGOS = HOME.resolve("logos");
    static final Map<String, Path> RULES = Map.of("en", HOME.resolve("rules/en.txt"), "es", HOME.resolve("rules/es.txt"));

    /** /photo?name=lamp.png */
    static byte[] photo(Visit visit) throws IOException {
        String name = visit.sent("name");
        Path file = PHOTOS.resolve(name).normalize();
@photo+        if (!file.startsWith(PHOTOS) || !name.endsWith(".png")) return null;
@photo-        if (!name.endsWith(".png")) return null;
        return read(file);
    }

    /** /manual?thing=lamp */
    static byte[] manual(Visit visit) throws IOException {
        String thing = visit.sent("thing");
@manual+        if (!thing.matches("[a-z0-9-]+")) return null;
@manual-        thing = thing.replace("../", "");
        return read(MANUALS.resolve(thing + ".txt"));
    }

    /** /logo?maker=vega.png */
    static byte[] logo(Visit visit) throws IOException {
@logo+        Path file = LOGOS.resolve(visit.sent("maker")).normalize();
@logo-        Path file = LOGOS.resolve(visit.sent("maker"));
        if (!file.startsWith(LOGOS)) return null;
        return read(file);
    }

    /** /rules?language=en */
    static byte[] rules(Visit visit) throws IOException {
        Path file = RULES.get(visit.sent("language"));
        return file == null ? null : read(file);
    }

    private static byte[] read(Path file) throws IOException { return Files.isRegularFile(file) ? Files.readAllBytes(file) : null; }
}
