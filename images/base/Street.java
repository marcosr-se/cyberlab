import java.io.IOException;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.*;

/** This lab has no internet. These are the few machines that the shop can reach, some in the street and some inside. */
public class Street {

    /** What a machine answers. When it says "it is not here, go there", that is in location. */
    public record Answer(int status, String type, byte[] body, String location) { }

    private static final Map<String, String> NAMES = Map.of(
        "photos.example", "203.0.113.20", "short.example", "198.51.100.9", "parcels.example", "192.0.2.44",
        "my-lamps.example", "192.168.1.20", "localhost", "127.0.0.1");

    /** From a name to its address, as InetAddress.getByName does with the names of the internet. */
    public static InetAddress lookup(String name) throws UnknownHostException {
        if (name == null) throw new UnknownHostException("there is no name");
        String known = NAMES.get(name.toLowerCase());
        if (known != null) return InetAddress.getByAddress(name, InetAddress.getByName(known).getAddress());
        if (name.matches("[0-9.]+|\\[?[0-9a-fA-F:.]*:[0-9a-fA-F:.]*]?")) return InetAddress.getByName(name);   // it is already an address
        throw new UnknownHostException(name);
    }

    /** Asks that machine for that page, as an HttpClient does. It does not follow anything by itself. */
    public static Answer get(InetAddress address, URI page) throws IOException {
        if (!"http".equals(page.getScheme())) throw new IOException("I only speak http");
        int port = page.getPort() < 0 ? 80 : page.getPort();
        String path = page.getPath().isEmpty() ? "/" : page.getPath();
        Answer answer = ask(address, port, path);
        String line = String.join(" ", Instant.now().truncatedTo(ChronoUnit.SECONDS).toString(), page.toString(), address.getHostAddress(), answer == null ? "-" : "" + answer.status()) + "\n";
        Files.writeString(Path.of("/var/log/site/outgoing.log"), line, StandardOpenOption.CREATE, StandardOpenOption.APPEND);
        if (answer == null) throw new IOException("nobody answers at " + address.getHostAddress() + ":" + port);
        return answer;
    }

    private static Answer ask(InetAddress address, int port, String path) throws IOException {
        if (address.isLoopbackAddress() || address.isAnyLocalAddress())
            return port == 9000 ? page("The shop, seen from inside", "Users connected: 14. To turn off the shop: /off") : null;
        return switch (address.getHostAddress() + ":" + port) {
            case "203.0.113.20:80" -> switch (path) {
                case "/lamp.png", "/compass.png", "/barometer.png" -> new Answer(200, "image/png", Files.readAllBytes(Path.of("/srv/street" + path)), null);
                case "/old/lamp.png" -> go("/lamp.png");
                default -> new Answer(404, "text/html", "Not here".getBytes(), null);
            };
            case "198.51.100.9:80" -> switch (path) {
                case "/k7" -> go("http://photos.example/compass.png");
                case "/z3" -> go("http://192.168.1.20/");
                case "/z4" -> go("http://localhost:9000/");
                default -> new Answer(404, "text/html", "Not here".getBytes(), null);
            };
            case "192.0.2.44:80" -> path.matches("/track/[0-9]+")
                ? new Answer(200, "text/plain", ("Parcel " + path.substring(7) + ": on its way, it arrives on Thursday.").getBytes(), null)
                : new Answer(404, "text/plain", "We do not have that parcel".getBytes(), null);
            case "192.168.1.20:80" -> page("Stock panel of Lantern Supplies", "Only for the people of the shop. " + Files.readString(Path.of("/srv/street/panel.txt")).strip());
            case "192.168.1.7:9100" -> page("Printer", "Paper: a little.");
            case "169.254.169.254:80" -> new Answer(200, "application/json", "{\"role\":\"shop\",\"key\":\"AKIA-NOT-A-REAL-ONE\",\"secret\":\"only-for-this-machine\"}".getBytes(), null);
            default -> null;
        };
    }

    private static Answer page(String title, String text) {
        return new Answer(200, "text/html", ("<h1>" + title + "</h1>\n<p>" + text + "</p>\n").getBytes(StandardCharsets.UTF_8), null);
    }

    private static Answer go(String where) { return new Answer(302, "text/html", new byte[0], where); }
}
