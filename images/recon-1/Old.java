import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;

/** The programs of the old shop. Usage: Old KIND ADDRESS PORT [TEXT] */
public class Old {
    public static void main(String[] args) throws Exception {
        String kind = args[0], text = args.length > 3 ? args[3] : "";
        try (ServerSocket server = new ServerSocket(Integer.parseInt(args[2]), 50, InetAddress.getByName(args[1]))) {
            while (true) {
                Socket client = server.accept();
                new Thread(() -> { try (client) { client.setSoTimeout(20_000); answer(kind, text, client); } catch (IOException e) { /* the visitor left */ } }).start();
            }
        }
    }

    static void answer(String kind, String text, Socket client) throws IOException {
        BufferedReader in = new BufferedReader(new InputStreamReader(client.getInputStream(), StandardCharsets.UTF_8));
        PrintWriter out = new PrintWriter(new OutputStreamWriter(client.getOutputStream(), StandardCharsets.UTF_8), true);
        if (kind.equals("web")) {
            for (String line = in.readLine(); line != null && !line.isEmpty(); line = in.readLine()) { }   // the whole request
            out.print("HTTP/1.0 200 OK\r\nServer: nginx/1.14.2\r\nContent-Type: text/html; charset=utf-8\r\n\r\n<h1>Lantern Supplies, the old shop</h1>\n<p>Storm lamps that we still have: " + stock() + "</p>\n");
            out.flush();
        } else if (kind.equals("data")) {
            out.println("LANTERN DATA. Write STOCK or CUSTOMERS.");
            String line = in.readLine();
            if ("STOCK".equals(line)) out.println(text);
            else if ("CUSTOMERS".equals(line)) out.println("Mia, Harbour street 4. Leo, Mill road 12. Sara, Tower square 1.");
        } else out.println(text);
    }

    /** The web asks the data, inside of the machine. */
    static String stock() {
        try (Socket data = new Socket("127.0.0.1", 5432)) {
            data.setSoTimeout(3000);
            BufferedReader in = new BufferedReader(new InputStreamReader(data.getInputStream(), StandardCharsets.UTF_8));
            in.readLine();
            data.getOutputStream().write("STOCK\n".getBytes());
            return in.readLine();
        } catch (IOException e) { return "we cannot look now"; }
    }
}
