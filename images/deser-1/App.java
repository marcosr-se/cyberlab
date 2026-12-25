import java.io.*;
import java.nio.file.*;
import java.util.*;

/** Lantern Supplies: a customer can keep an order in a file, and open it another day. */
public class App {

    static final Map<String, Integer> prices = Map.of("lamp", 35, "compass", 20, "barometer", 48);

    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.get("/", App::home);
        web.post("/save", App::save);
        web.post("/open", App::open);
        web.start(80);
    }

    static Web.Reply home(Web.Request request) throws IOException {
        return Web.page("Lantern Supplies", """
            <p>In the window today: <b>%s</b></p>
            <p>%s</p>
            <form method="post" action="/save">
              <p>I want <input name="number" value="1" size="3"> of <select name="what"><option>lamp</option><option>compass</option><option>barometer</option></select>
              <button>Keep it in a file</button></p>
            </form>
            <form method="post" action="/open" enctype="multipart/form-data">
              <p><label>I have a file <input type="file" name="file"></label> <button>Open it</button></p>
            </form>""".formatted(Web.escape(Files.readString(Path.of("window.txt"))), Web.escape(Files.readString(Path.of("hours.txt")))));
    }

    static Web.Reply save(Web.Request request) throws IOException {
        String what = request.form.getOrDefault("what", "");
        int number;
        try { number = Integer.parseInt(request.form.getOrDefault("number", "")); }
        catch (NumberFormatException e) { return Web.page(400, "How many?", ""); }
        if (!prices.containsKey(what) || number < 1 || number > 50) return Web.page(400, "We cannot do that order", "");
        byte[] file = write(new Order(what, number, prices.get(what)));
        return new Web.Reply(200, file, "application/octet-stream").header("Content-Disposition", "attachment; filename=\"order.sav\"");
    }

    static Web.Reply open(Web.Request request) {
        Web.Upload file = request.files.get("file");
        if (file == null) return Web.page(400, "We need a file", "");
        try {
            Order order = read(file.data());
            return Web.page("Your order", "<p>%d x %s: <b>%d euros</b></p>".formatted(order.number, Web.escape(order.what), order.number * order.price));
        } catch (Exception e) {
            System.err.println("open: " + e);
            return Web.page(400, "That is not an order", "<p><a href=\"/\">Back</a></p>");
        }
    }

    /** From an order to the bytes of a file. */
    static byte[] write(Order order) throws IOException {
        ByteArrayOutputStream bytes = new ByteArrayOutputStream();
        ObjectOutputStream out = new ObjectOutputStream(bytes);
        out.writeObject(order);
        out.flush();
        return bytes.toByteArray();
    }

    /** From the bytes of a file to an order. */
    static Order read(byte[] file) throws Exception {
        ObjectInputStream in = new ObjectInputStream(new ByteArrayInputStream(file));
        Object thing = in.readObject();
        if (!(thing instanceof Order)) throw new IOException("that is not an order");
        return (Order) thing;
    }
}
