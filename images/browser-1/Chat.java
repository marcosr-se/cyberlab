import com.sun.net.httpserver.*;
import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.security.*;
import java.util.*;

/** A small WebSocket: the first request, and the messages that come after it. In a real program, use a library. */
public class Chat {

    /** What to answer to each message. */
    public interface Listener { String message(String text) throws Exception; }

    /** The yes to a conversation. */
    static class Open extends Web.Reply {
        final Listener listener;
        Open(Listener listener) { super(101, new byte[0], "text/plain"); headers.clear(); header("Connection", "close"); this.listener = listener; }
    }

    public static Web.Reply open(Listener listener) { return new Open(listener); }

    /** Listens on a port. The handler looks at the first request, and says yes with open(…) or no with any other answer. */
    public static void start(int port, Web.Handler handler) {
        Thread door = new Thread(() -> {
            try (ServerSocket server = new ServerSocket(port)) {
                while (true) {
                    Socket s = server.accept();
                    new Thread(() -> {
                        try (s) {
                            s.setSoTimeout(60_000);
                            serve(s.getInputStream(), s.getOutputStream(), handler, (InetSocketAddress) s.getRemoteSocketAddress());
                        } catch (Exception e) { /* the visitor has gone */ }
                    }).start();
                }
            } catch (IOException e) { System.err.println("The chat does not start: " + e.getMessage()); }
        });
        door.setDaemon(true);
        door.start();
    }

    static void serve(InputStream in, OutputStream out, Web.Handler handler, InetSocketAddress from) throws Exception {
        String[] first = line(in).split(" ");
        Headers headers = new Headers();
        for (String l; !(l = line(in)).isEmpty(); ) {
            int i = l.indexOf(':');
            if (i > 0) headers.add(l.substring(0, i), l.substring(i + 1).strip());
        }
        String key = headers.getFirst("Sec-WebSocket-Key");
        Web.Reply reply;
        try { reply = key == null ? new Web.Reply(400, "This door is only for the chat.\n") : handler.handle(new Web.Request(new Call(first[0], first[1], headers, from))); }
        catch (Exception e) { e.printStackTrace(); reply = new Web.Reply(500, "The chat has failed.\n"); }
        StringBuilder head = new StringBuilder("HTTP/1.1 " + reply.status + (reply.status == 101 ? " Switching Protocols" : " No") + "\r\n");
        reply.headers.forEach((k, v) -> head.append(k).append(": ").append(v).append("\r\n"));
        if (!(reply instanceof Open open)) {
            out.write(text(head + "Content-Length: " + reply.body.length + "\r\nConnection: close\r\n\r\n"));
            out.write(reply.body);
            out.flush();
            return;
        }
        head.delete(head.indexOf("Connection: close"), head.length());          // the port 80 hangs up, and this one does not
        out.write(text(head + "Upgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: " + accept(key) + "\r\n\r\n"));
        out.flush();
        for (String message; (message = read(in)) != null; ) {
            String answer;
            try { answer = open.listener.message(message); }
            catch (Exception e) { e.printStackTrace(); answer = "the chat has failed"; }
            write(out, 1, text(answer), false);
        }
        write(out, 8, new byte[0], false);
    }

    /** The server repeats the key in its own way, to show that it knows what a WebSocket is. */
    static String accept(String key) throws GeneralSecurityException {
        return Base64.getEncoder().encodeToString(MessageDigest.getInstance("SHA-1").digest(text(key + "258EAFA5-E914-47DA-95CA-C5AB0DC85B11")));
    }

    /** One message, or null if the other side has said goodbye. */
    static String read(InputStream in) throws IOException {
        while (true) {
            int first = in.read(), second = in.read();
            if (second < 0) return null;
            long size = second & 127;
            if (size > 125) { int bytes = size == 126 ? 2 : 8; size = 0; for (int i = 0; i < bytes; i++) size = size << 8 | in.read(); }
            if (size < 0 || size > 10_000) return null;
            byte[] mask = (second & 128) != 0 ? in.readNBytes(4) : new byte[4], data = in.readNBytes((int) size);
            for (int i = 0; i < data.length; i++) data[i] ^= mask[i % 4];
            if ((first & 15) == 8) return null;
            if ((first & 15) == 1) return new String(data, StandardCharsets.UTF_8);
        }
    }

    static void write(OutputStream out, int kind, byte[] data, boolean masked) throws IOException {
        ByteArrayOutputStream all = new ByteArrayOutputStream();
        all.write(128 | kind);
        int m = masked ? 128 : 0;
        if (data.length < 126) all.write(m | data.length);
        else { all.write(m | 126); all.write(data.length >> 8); all.write(data.length); }
        byte[] mask = new byte[4];
        if (masked) { new SecureRandom().nextBytes(mask); all.write(mask); }
        for (int i = 0; i < data.length; i++) all.write(data[i] ^ mask[i % 4]);
        out.write(all.toByteArray());
        out.flush();
    }

    private static byte[] text(Object s) { return s.toString().getBytes(StandardCharsets.UTF_8); }

    private static String line(InputStream in) throws IOException {
        StringBuilder l = new StringBuilder();
        for (int c; (c = in.read()) != '\n'; ) {
            if (c < 0 || l.length() > 8000) throw new EOFException();
            if (c != '\r') l.append((char) c);
        }
        return l.toString();
    }

    /** chat ORIGIN MESSAGE…: plays the browser of Mia, in a page of that origin. */
    public static void main(String[] args) throws Exception {
        if (args.length < 2) { System.out.println("chat ORIGIN MESSAGE    for example: chat https://lantern.example points"); return; }
        try (Socket s = new Socket("localhost", 81)) {
            s.setSoTimeout(5000);
            talk(s.getInputStream(), s.getOutputStream(), args);
        } catch (IOException e) { System.out.println("The chat does not answer: " + e.getMessage()); }
    }

    static void talk(InputStream in, OutputStream out, String[] args) throws IOException {
        byte[] key = new byte[16];
        new SecureRandom().nextBytes(key);
        System.out.println("--> GET /chat    Origin: " + args[0] + "    Upgrade: websocket");
        out.write(text("GET /chat HTTP/1.1\r\nHost: lantern.example\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Version: 13\r\nSec-WebSocket-Key: "
            + Base64.getEncoder().encodeToString(key) + "\r\nOrigin: " + args[0] + "\r\n\r\n"));
        out.flush();
        String status = line(in);
        System.out.println("<-- " + status.replace("HTTP/1.1 ", ""));
        while (!line(in).isEmpty()) { }
        if (!status.contains(" 101 ")) { System.out.println("There is no conversation."); return; }
        for (int i = 1; i < args.length; i++) {
            System.out.println("--> " + args[i]);
            write(out, 1, text(args[i]), true);
            System.out.println("<-- " + read(in));
        }
        write(out, 8, new byte[0], true);
    }

    /** The first request, in the shape that Web.Request knows how to read. */
    private static class Call extends HttpExchange {
        private final String method;
        private final URI uri;
        private final Headers headers, answer = new Headers();
        private final InetSocketAddress from;
        Call(String method, String uri, Headers headers, InetSocketAddress from) { this.method = method; this.uri = URI.create(uri); this.headers = headers; this.from = from; }
        public Headers getRequestHeaders() { return headers; }
        public Headers getResponseHeaders() { return answer; }
        public URI getRequestURI() { return uri; }
        public String getRequestMethod() { return method; }
        public HttpContext getHttpContext() { return null; }
        public void close() { }
        public InputStream getRequestBody() { return InputStream.nullInputStream(); }
        public OutputStream getResponseBody() { return OutputStream.nullOutputStream(); }
        public void sendResponseHeaders(int code, long length) { }
        public InetSocketAddress getRemoteAddress() { return from; }
        public int getResponseCode() { return -1; }
        public InetSocketAddress getLocalAddress() { return from; }
        public String getProtocol() { return "HTTP/1.1"; }
        public Object getAttribute(String name) { return null; }
        public void setAttribute(String name, Object value) { }
        public void setStreams(InputStream i, OutputStream o) { }
        public HttpPrincipal getPrincipal() { return null; }
    }
}
