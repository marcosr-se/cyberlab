import java.net.ServerSocket;

/** Three doors: the shop for everybody, a panel for the office, and a database that only the machine itself should use. */
public class App {
    public static void main(String[] args) throws Exception {
        Web shop = new Web();
        shop.get("/", q -> Web.page("Lantern Supplies", "<p>Lamps, batteries and good advice.</p>"));
        shop.start(80);
        Web panel = new Web();
        panel.get("/", q -> Web.page("Stock panel", "<p>312 lamps, 40 batteries.</p>"));
        panel.start(9000);
        ServerSocket database = new ServerSocket(5432);
        while (true) try (var client = database.accept()) { client.getOutputStream().write("database ready\n".getBytes()); } catch (Exception e) { /* the visitor left */ }
    }
}
