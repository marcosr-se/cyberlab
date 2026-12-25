import java.io.*;
import java.net.Socket;
import java.nio.charset.StandardCharsets;

/** The website of the office. It keeps nothing itself: who has logged in is in the memory of Redis, in this same machine. */
public class App {

    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.get("/", App::home);
        web.start(80);
    }

    static Web.Reply home(Web.Request request) throws Exception {
        String visits = redis("INCR", "visits");
        String card = request.cookies.getOrDefault("session", "");
        String name = card.isEmpty() ? null : redis("GET", "session:" + card);
        if (name == null) return Web.page("Lantern", "<p>Hello, visitor. You are not logged in.</p><p>Visits today: " + visits + "</p>");
        String note = redis("GET", "note:" + name);
        return Web.page("Lantern", "<p>Hello, " + Web.escape(name) + ".</p><p>Your private note: " + Web.escape(note == null ? "nothing" : note) + "</p><p>Visits today: " + visits + "</p>");
    }

    /** Sends one command to Redis and reads its answer, which is a number, a text or nothing. */
    static String redis(String... words) throws IOException {
        try (Socket socket = new Socket("127.0.0.1", 6379)) {
            StringBuilder command = new StringBuilder("*" + words.length + "\r\n");
            for (String word : words) command.append("$").append(word.getBytes(StandardCharsets.UTF_8).length).append("\r\n").append(word).append("\r\n");
            socket.getOutputStream().write(command.toString().getBytes(StandardCharsets.UTF_8));
            BufferedReader answer = new BufferedReader(new InputStreamReader(socket.getInputStream(), StandardCharsets.UTF_8));
            String first = answer.readLine();
            if (first == null || first.equals("$-1")) return null;
            if (first.startsWith("-")) throw new IOException("Redis says no: " + first);
            return first.startsWith("$") ? answer.readLine() : first.substring(1);
        }
    }
}
