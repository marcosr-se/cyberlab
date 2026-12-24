import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;

/** The network services of the weather station. Usage: Station KIND PORT... */
public class Station {
    interface Talk { void with(BufferedReader in, PrintWriter out) throws IOException; }

    static String flag(String name) throws IOException { return Files.readString(Path.of("/etc/station/" + name + ".flag")).trim(); }

    public static void main(String[] args) throws Exception {
        Talk talk = switch (args[0]) {
            case "weather" -> (in, out) -> {
                out.println("LANTERN WEATHER SERVICE");
                out.println("Type HELLO and press Enter.");
                String line = in.readLine();
                if (line != null && line.trim().equalsIgnoreCase("HELLO")) out.println("Hello, operator. " + flag("talk"));
                else out.println("I only understand HELLO.");
            };
            case "debug" -> (in, out) -> {
                out.println("DEBUG CONSOLE. Remove it before going live!");
                out.println(flag("hidden"));
            };
            case "web" -> (in, out) -> {
                String line;
                do line = in.readLine(); while (line != null && !line.isEmpty()); // the whole request
                out.print("HTTP/1.0 200 OK\r\nContent-Type: text/plain\r\n\r\nLantern weather station\n");
                out.flush();
            };
            default -> (in, out) -> out.println("Nothing here yet.");
        };
        for (int i = 1; i < args.length; i++) {
            ServerSocket server = new ServerSocket(Integer.parseInt(args[i]));
            new Thread(() -> serve(server, talk)).start();
        }
    }

    static void serve(ServerSocket server, Talk talk) {
        while (true) {
            try {
                Socket client = server.accept();
                new Thread(() -> {
                    try (client) {
                        client.setSoTimeout(60_000);
                        talk.with(new BufferedReader(new InputStreamReader(client.getInputStream(), StandardCharsets.UTF_8)),
                            new PrintWriter(new OutputStreamWriter(client.getOutputStream(), StandardCharsets.UTF_8), true));
                    } catch (IOException e) { /* the visitor left */ }
                }).start();
            } catch (IOException e) { return; }
        }
    }
}
