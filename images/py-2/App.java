import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.concurrent.ThreadLocalRandom;

/** Three things to practise with: a page with a log, a service that asks sums, and some open ports. */
public class App {
    public static void main(String[] args) throws Exception {
        String log = Files.readString(Path.of("visits.txt")), flag = Files.readString(Path.of("sums.flag")).trim();
        for (String port : Files.readAllLines(Path.of("ports.txt"))) listen(Integer.parseInt(port.trim()), (in, out) -> out.println("Lantern sensor"));
        listen(4000, (in, out) -> sums(in, out, flag));
        Web web = new Web();
        web.get("/", q -> Web.page("Lantern tools", "<p>The visits of today are in <a href=\"/visits.txt\">/visits.txt</a>.</p>"));
        web.get("/visits.txt", q -> new Web.Reply(200, log));
        web.start(80);
    }

    interface Talk { void with(BufferedReader in, PrintWriter out) throws IOException; }

    static void sums(BufferedReader in, PrintWriter out, String flag) throws IOException {
        long start = System.currentTimeMillis();
        out.println("50 sums in 10 seconds. Ready?");
        for (int i = 0; i < 50; i++) {
            int a = ThreadLocalRandom.current().nextInt(100, 1000), b = ThreadLocalRandom.current().nextInt(100, 1000);
            out.println(a + " + " + b);
            String answer = in.readLine();
            if (answer == null) return;
            if (!answer.trim().equals("" + (a + b))) { out.println("Wrong. It was " + (a + b) + "."); return; }
            if (System.currentTimeMillis() - start > 10_000) { out.println("Too slow."); return; }
        }
        out.println("Well done. " + flag);
    }

    static void listen(int port, Talk talk) throws IOException {
        ServerSocket server = new ServerSocket(port);
        new Thread(() -> {
            while (true) {
                try {
                    Socket client = server.accept();
                    new Thread(() -> {
                        try (client) {
                            client.setSoTimeout(30_000);
                            talk.with(new BufferedReader(new InputStreamReader(client.getInputStream(), StandardCharsets.UTF_8)),
                                new PrintWriter(new OutputStreamWriter(client.getOutputStream(), StandardCharsets.UTF_8), true));
                        } catch (IOException e) { /* the visitor left */ }
                    }).start();
                } catch (IOException e) { return; }
            }
        }).start();
    }
}
