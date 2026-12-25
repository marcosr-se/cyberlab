import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.InetSocketAddress;
import java.net.URLDecoder;
import java.nio.charset.Charset;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.*;
import java.util.concurrent.Executors;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** A very small web framework, so that every site of the lab fits in one readable file. */
public class Web {

    public interface Handler { Reply handle(Request request) throws Exception; }

    /** A file that came in a form. The visitor also chose its name and its type. */
    public record Upload(String name, String type, byte[] data) { }

    /** What the browser sent. Every value here was chosen by the visitor. */
    public static class Request {
        public final String method, path;
        /** Where the request comes from. The visitor cannot choose it. */
        public final String address;
        public final Map<String, String> query, form, cookies = new HashMap<>();
        public final Map<String, Upload> files = new HashMap<>();
        /** The body as it came, for the pages that receive JSON and not a form. */
        public final String text;
        /** Who is asking, for the access log. The site fills it in. */
        public String user = "-";
        private final HttpExchange exchange;

        Request(HttpExchange x) throws IOException {
            exchange = x;
            method = x.getRequestMethod();
            address = x.getRemoteAddress().getAddress().getHostAddress();
            path = x.getRequestURI().getPath();
            query = parse(x.getRequestURI().getRawQuery());
            String type = header("Content-Type");
            boolean withFiles = type != null && type.startsWith("multipart/form-data") && type.contains("boundary=");
            byte[] body = x.getRequestBody().readNBytes(withFiles ? 8_000_000 : 100_000);
            text = withFiles ? "" : new String(body, StandardCharsets.UTF_8);
            form = parse(text);
            if (withFiles) readParts(body, type.replaceFirst(".*boundary=\"?([^\";]+).*", "$1"));
            String header = header("Cookie");
            if (header != null) for (String part : header.split(";")) {
                int i = part.indexOf('=');
                if (i > 0) cookies.put(part.substring(0, i).trim(), part.substring(i + 1).trim());
            }
        }

        /** A form with files comes in parts. Each one has its own headers, an empty line, and what it brings. */
        private void readParts(byte[] body, String boundary) {
            Charset bytes = StandardCharsets.ISO_8859_1; // one character for each byte, so nothing is lost
            for (String part : ("\r\n" + new String(body, bytes)).split(Pattern.quote("\r\n--" + boundary))) {
                int end = part.indexOf("\r\n\r\n");
                if (end < 0) continue;
                String head = new String(part.substring(0, end).getBytes(bytes), StandardCharsets.UTF_8);
                byte[] data = part.substring(end + 4).getBytes(bytes);
                String name = find(head, "[; ]name=\"([^\"]*)\""), file = find(head, "filename=\"([^\"]*)\"");
                if (name == null) continue;
                if (file == null) form.putIfAbsent(name, new String(data, StandardCharsets.UTF_8));
                else if (!file.isEmpty()) files.putIfAbsent(name, new Upload(file, find(head, "(?i)content-type: *([^\r\n]*)"), data));
            }
        }

        private static String find(String text, String pattern) {
            Matcher m = Pattern.compile(pattern).matcher(text);
            return m.find() ? m.group(1) : null;
        }

        public String header(String name) { return exchange.getRequestHeaders().getFirst(name); }

        /** The last piece of the address: 1042 in /orders/1042 */
        public String last() { return path.substring(path.lastIndexOf('/') + 1); }
    }

    /** What the site answers. */
    public static class Reply {
        public final int status;
        public final byte[] body;
        public final Map<String, String> headers = new LinkedHashMap<>();

        public Reply(int status, String page) { this(status, page.getBytes(StandardCharsets.UTF_8), "text/html; charset=utf-8"); }

        /** Something that is not a page, such as a photo. */
        public Reply(int status, byte[] body, String type) { this.status = status; this.body = body; header("Content-Type", type); }

        public Reply header(String name, String value) { headers.put(name, value); return this; }
    }

    /** How the pages look. It has an address of its own, so that the source of a page is short enough to read. */
    private static final String STYLE = """
        body { font: 17px/1.6 system-ui; max-width: 42rem; margin: 3rem auto; padding: 0 1rem; color: #1c2430 }
        input, button { font: inherit; padding: .35rem .6rem }
        table { border-collapse: collapse } td, th { border: 1px solid #c9d0d8; padding: .35rem .8rem; text-align: left }
        """;

    private final Map<String, Handler> routes = new HashMap<>();

    /** The path can end in "/*": then the last piece is anything, and request.last() gives it. */
    public void get(String path, Handler handler) { on("GET", path, handler); }

    public void post(String path, Handler handler) { on("POST", path, handler); }

    public void on(String method, String path, Handler handler) { routes.put(method + " " + path, handler); }

    /** What to answer when nobody else has that address. */
    public void anyOther(Handler handler) { routes.put("GET *", handler); }

    public static Reply page(String title, String content) { return page(200, title, content); }

    public static Reply page(int status, String title, String content) {
        return new Reply(status, "<!doctype html>\n<html lang=\"en\">\n<meta charset=\"utf-8\">\n<title>" + escape(title) + "</title>\n"
            + "<link rel=\"stylesheet\" href=\"/style.css\">\n<h1>" + escape(title) + "</h1>\n" + content + "\n</html>\n");
    }

    public static Reply json(int status, String text) { return new Reply(status, (text + "\n").getBytes(StandardCharsets.UTF_8), "application/json"); }

    public static Reply redirect(String to) { return new Reply(302, "").header("Location", to); }

    /** Turns text into harmless text for a page. */
    public static String escape(String s) {
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }

    public void start(int port) throws IOException {
        HttpServer server = HttpServer.create(new InetSocketAddress(port), 0);
        server.setExecutor(Executors.newFixedThreadPool(16));
        server.createContext("/", this::answer);
        server.start();
    }

    private void answer(HttpExchange x) throws IOException {
        if (x.getRequestURI().getPath().equals("/style.css")) { // not a page: it does not go to the access log
            byte[] css = STYLE.getBytes(StandardCharsets.UTF_8);
            x.getResponseHeaders().set("Content-Type", "text/css");
            x.sendResponseHeaders(200, css.length);
            x.getResponseBody().write(css);
            x.close();
            return;
        }
        Reply reply;
        String user = "-";
        try {
            Request request = new Request(x);
            String wanted = request.method.equals("HEAD") ? "GET" : request.method;
            String family = request.path.replaceFirst("[^/]+$", "*");
            Handler handler = routes.getOrDefault(wanted + " " + request.path, family.equals("/*") ? null : routes.get(wanted + " " + family));
            if (handler != null) reply = handler.handle(request);
            else if (routes.containsKey("GET " + request.path) || routes.containsKey("POST " + request.path))
                reply = page(405, "405 Method Not Allowed", "<p>This page does not accept " + escape(request.method) + ".</p>");
            else if (wanted.equals("GET") && routes.containsKey("GET *")) reply = routes.get("GET *").handle(request);
            else reply = page(404, "404 Not Found", "<p>There is nothing here.</p>");
            user = request.user;
        } catch (Exception e) {
            e.printStackTrace();
            reply = page(500, "500 Internal Server Error", "<p>The site has failed.</p>");
        }
        byte[] data = reply.body;
        reply.headers.forEach((k, v) -> x.getResponseHeaders().add(k, v));
        boolean empty = x.getRequestMethod().equals("HEAD") || data.length == 0;
        log(x, user, reply.status);
        x.sendResponseHeaders(reply.status, empty ? -1 : data.length);
        if (!empty) x.getResponseBody().write(data);
        x.close();
    }

    /** One line for each request: time, address, user, method, page, result. */
    private static synchronized void log(HttpExchange x, String user, int status) {
        String line = String.join(" ", Instant.now().truncatedTo(ChronoUnit.SECONDS).toString(),
            x.getRemoteAddress().getAddress().getHostAddress(), user, x.getRequestMethod(), x.getRequestURI().toString(), "" + status) + "\n";
        try { Files.writeString(Path.of("/var/log/site/access.log"), line, StandardOpenOption.CREATE, StandardOpenOption.APPEND); }
        catch (IOException e) { e.printStackTrace(); }
    }

    private static Map<String, String> parse(String text) {
        Map<String, String> values = new HashMap<>();
        if (text != null) for (String pair : text.split("&")) {
            int i = pair.indexOf('=');
            if (i > 0) values.putIfAbsent(decode(pair.substring(0, i)), decode(pair.substring(i + 1)));
        }
        return values;
    }

    private static String decode(String s) { return URLDecoder.decode(s, StandardCharsets.UTF_8); }
}
