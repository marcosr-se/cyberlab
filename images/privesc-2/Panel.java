import com.sun.net.httpserver.*;
import java.net.*;
import java.nio.file.*;

/** The panel of the warehouse. It only listens on 127.0.0.1, so it asks nobody who they are. */
public class Panel {
    public static void main(String[] args) throws Exception {
        HttpServer server = HttpServer.create(new InetSocketAddress("127.0.0.1", 9090), 0);
        server.createContext("/", x -> answer(x, 200, "Panel of the warehouse\n\n  /show?file=/srv/notes/today.txt     shows a file\n"));
        server.createContext("/show", x -> {
            String query = x.getRequestURI().getQuery(), file = query != null && query.startsWith("file=") ? query.substring(5) : "/srv/notes/today.txt";
            try { answer(x, 200, Files.readString(Path.of(file))); }
            catch (AccessDeniedException e) { answer(x, 403, "I cannot open that file.\n"); }
            catch (Exception e) { answer(x, 404, "I cannot find that file.\n"); }
        });
        server.start();
    }

    static void answer(HttpExchange x, int code, String text) throws java.io.IOException {
        byte[] b = text.getBytes("UTF-8");
        x.sendResponseHeaders(code, b.length); x.getResponseBody().write(b); x.close();
    }
}
