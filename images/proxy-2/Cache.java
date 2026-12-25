import com.sun.net.httpserver.*;
import java.io.*;
import java.lang.reflect.Field;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.util.*;
import java.util.concurrent.TimeUnit;

/** A small cache that stands in front of a website. It keeps a copy of some answers, for one minute. */
public class Cache extends Web {
    private static final long LIFE = TimeUnit.SECONDS.toNanos(60);
    private static final String MINE = "10.0.0.2";                 // the address that the shop sees

    public interface Key { String of(Web.Request request); }
    public interface Keep { boolean may(Web.Request request, Web.Reply reply); }

    private record Copy(Web.Reply reply, long since) { }

    private final Key key;
    private final Keep keep;
    private final Map<String, Copy> copies = Collections.synchronizedMap(new LinkedHashMap<>() {
        protected boolean removeEldestEntry(Map.Entry<String, Copy> oldest) { return size() > 500; }
    });

    public Cache(Key key, Keep keep) { this.key = key; this.keep = keep; }

    @Override public void on(String method, String path, Handler handler) { super.on(method, path, request -> pass(request, handler)); }

    private Web.Reply pass(Web.Request request, Handler shop) throws Exception {
        Web.Request sent = forShop(request);
        try {
            if (!sent.method.equals("GET")) return shop.handle(sent);
            String name = key.of(sent);
            Copy copy = copies.get(name);
            long now = System.nanoTime();
            if (copy != null && now - copy.since < LIFE)
                return twin(copy.reply).header("Age", "" + TimeUnit.NANOSECONDS.toSeconds(now - copy.since)).header("X-Cache", "hit");
            Web.Reply reply = shop.handle(sent);
            if (keep.may(sent, reply)) copies.put(name, new Copy(twin(reply), now));
            return reply.header("X-Cache", "miss");
        } finally { request.user = sent.user; }
    }

    private static Web.Reply twin(Web.Reply reply) {
        Web.Reply other = new Web.Reply(reply.status, reply.body, "");
        other.headers.clear();
        other.headers.putAll(reply.headers);
        return other;
    }

    /** The same request, as it arrives at the shop: it comes from the cache, with the address of the visitor at the END of X-Forwarded-For. */
    private static Web.Request forShop(Web.Request request) throws Exception {
        Field field = Web.Request.class.getDeclaredField("exchange");
        field.setAccessible(true);
        HttpExchange x = (HttpExchange) field.get(request);
        Headers headers = new Headers();
        x.getRequestHeaders().forEach((name, values) -> values.forEach(v -> headers.add(name, v)));
        List<String> before = new ArrayList<>(headers.getOrDefault("X-Forwarded-For", List.of()));
        before.add(request.address);
        headers.set("X-Forwarded-For", String.join(", ", before));
        return new Web.Request(new Call(x.getRequestMethod(), x.getRequestURI(), headers, request.text));
    }

    /** Runs something every fifteen minutes. */
    public void everyQuarter(Runnable what) {
        Thread clock = new Thread(() -> { while (true) { try { TimeUnit.MINUTES.sleep(15); } catch (InterruptedException e) { return; } what.run(); } });
        clock.setDaemon(true);
        clock.start();
    }

    /** A request, in the shape that Web.Request knows how to read. */
    private static class Call extends HttpExchange {
        private final String method, body;
        private final URI uri;
        private final Headers headers, answer = new Headers();
        Call(String method, URI uri, Headers headers, String body) { this.method = method; this.uri = uri; this.headers = headers; this.body = body; }
        public Headers getRequestHeaders() { return headers; }
        public Headers getResponseHeaders() { return answer; }
        public URI getRequestURI() { return uri; }
        public String getRequestMethod() { return method; }
        public HttpContext getHttpContext() { return null; }
        public void close() { }
        public InputStream getRequestBody() { return new ByteArrayInputStream(body.getBytes(StandardCharsets.UTF_8)); }
        public OutputStream getResponseBody() { return OutputStream.nullOutputStream(); }
        public void sendResponseHeaders(int code, long length) { }
        public InetSocketAddress getRemoteAddress() { return new InetSocketAddress(MINE, 40000); }
        public int getResponseCode() { return -1; }
        public InetSocketAddress getLocalAddress() { return new InetSocketAddress(MINE, 80); }
        public String getProtocol() { return "HTTP/1.1"; }
        public Object getAttribute(String name) { return null; }
        public void setAttribute(String name, Object value) { }
        public void setStreams(InputStream i, OutputStream o) { }
        public HttpPrincipal getPrincipal() { return null; }
    }
}
