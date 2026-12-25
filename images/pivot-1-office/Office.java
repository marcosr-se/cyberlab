import com.sun.net.httpserver.HttpServer;
import java.net.InetSocketAddress;
import java.nio.file.*;

/** The machine of the office: the panel (80), the stock (5432), and something that somebody left on. */
public class Office {
    static void answer(int port, String text) throws Exception {
        HttpServer server = HttpServer.create(new InetSocketAddress(port), 0);
        server.createContext("/", x -> { byte[] b = text.getBytes(); x.sendResponseHeaders(200, b.length); x.getResponseBody().write(b); x.close(); });
        server.start();
    }
    public static void main(String[] args) throws Exception {
        answer(80, "The panel of the office. Salaries, holidays and contracts.\nCode of the day: " + args[0] + "\n");
        answer(5432, "37\n");
        answer(Integer.parseInt(args[1]), "The draw of the Christmas dinner of 2021. Good luck!\n");
    }
}
