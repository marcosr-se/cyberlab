import com.sun.net.httpserver.*;
import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.*;

/** Stands in for the network when there is none: each request is a file, and so is each answer. */
public class Dry extends HttpExchange {
    public static void serve(HttpHandler handler) throws IOException {
        Path wire = Path.of(System.getenv("DRY_WIRE"));
        ExecutorService pool = Executors.newFixedThreadPool(16);
        Thread loop = new Thread(() -> {
            while (true) {
                try (DirectoryStream<Path> waiting = Files.newDirectoryStream(wire, "*.req")) {
                    for (Path p : waiting) {
                        byte[] data = Files.readAllBytes(p);
                        Files.delete(p);
                        String answer = p.toString().replace(".req", ".res");
                        pool.execute(() -> { try { handler.handle(new Dry(data, answer)); } catch (Exception e) { e.printStackTrace(); } });
                    }
                    Thread.sleep(3);
                } catch (Exception e) { e.printStackTrace(); }
            }
        });
        loop.start();
        Files.writeString(wire.resolve("up"), "");
    }

    private final Headers in = new Headers(), out = new Headers();
    private final String method, answer;
    private final URI uri;
    private final InputStream body;
    private final ByteArrayOutputStream reply = new ByteArrayOutputStream();
    private int status;

    Dry(byte[] data, String answer) {
        String text = new String(data, StandardCharsets.ISO_8859_1);
        int end = text.indexOf("\n\n");
        String[] lines = text.substring(0, end).split("\n");
        method = lines[0]; uri = URI.create(lines[1]); this.answer = answer;
        for (int i = 2; i < lines.length; i++) in.add(lines[i].substring(0, lines[i].indexOf(':')), lines[i].substring(lines[i].indexOf(':') + 1).trim());
        body = new ByteArrayInputStream(data, end + 2, data.length - end - 2);
    }

    public void close() {
        try {
            StringBuilder head = new StringBuilder(status + "\n");
            out.forEach((k, vs) -> vs.forEach(v -> head.append(k).append(": ").append(v).append("\n")));
            ByteArrayOutputStream all = new ByteArrayOutputStream();
            all.write((head + "\n").getBytes(StandardCharsets.ISO_8859_1)); all.write(reply.toByteArray());
            Files.write(Path.of(answer + ".tmp"), all.toByteArray());
            Files.move(Path.of(answer + ".tmp"), Path.of(answer));
        } catch (IOException e) { throw new UncheckedIOException(e); }
    }
    public Headers getRequestHeaders() { return in; }
    public Headers getResponseHeaders() { return out; }
    public URI getRequestURI() { return uri; }
    public String getRequestMethod() { return method; }
    public HttpContext getHttpContext() { return null; }
    public InputStream getRequestBody() { return body; }
    public OutputStream getResponseBody() { return reply; }
    public void sendResponseHeaders(int code, long length) { status = code; }
    public InetSocketAddress getRemoteAddress() { return new InetSocketAddress(in.getFirst("X-dry-from"), 40000); }
    public int getResponseCode() { return status; }
    public InetSocketAddress getLocalAddress() { return new InetSocketAddress("10.13.37.10", 80); }
    public String getProtocol() { return "HTTP/1.1"; }
    public Object getAttribute(String name) { return null; }
    public void setAttribute(String name, Object value) { }
    public void setStreams(InputStream i, OutputStream o) { }
    public HttpPrincipal getPrincipal() { return null; }
}
