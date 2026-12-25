import java.nio.file.*;
import java.util.*;

/** Tries the pages of the shop, with good visitors and with others. It stops at the first thing that is wrong. */
public class Try {
    static final List<String> texts = new ArrayList<>(), mail = new ArrayList<>();
    static Object[] values;
    static String[] command;

    static void say(String problem) { System.out.println(problem); System.exit(1); }

    static Visit visit(String user, String... pairs) {
        Map<String, String> sent = new HashMap<>();
        for (int i = 0; i < pairs.length; i += 2) sent.put(pairs[i], pairs[i + 1]);
        return new Visit(user, sent);
    }

    interface Page { Object show() throws Exception; }

    static Object show(String name, Page page) {
        try { return page.show(); }
        catch (Throwable e) { say(name + " fails with a normal visitor, or with a strange one: " + e); return null; }
    }

    public static void main(String[] args) throws Exception {
        Shop.tools = new Shop.Tools() {
            public List<Map<String, String>> ask(String sql, Object... v) { texts.add(sql); values = v; return List.of(); }
            public String run(String... c) { command = c; return "done"; }
            public void email(String user, String text) { mail.add(user + " " + text); }
        };
        if (args[0].equals("values")) { search(); papers(); pages(); jobs(); System.out.println("What the visitor writes is only a value, in every page."); }
        else { orders(); codes(); System.out.println("Each order has its owner, and each code is good for one time."); }
    }

    /** The text that goes to the database must not change with what the visitor writes, and the value must arrive. */
    static void query(String name, Page honest, Page strange, String... wanted) {
        texts.clear(); show(name, honest);
        if (texts.size() != 1) say("Search." + name + " does not ask the database, or asks more than once.");
        String text = texts.get(0);
        for (String w : wanted) if (!Arrays.asList(values).contains(w) && !text.contains(w)) say("Search." + name + " does not look for what the visitor has written: " + w);
        texts.clear(); show(name, strange);
        for (String t : texts) if (t.contains("QUOTE'")) say("In Search." + name + ", what the visitor writes is still a piece of the SQL.");
    }

    static void search() {
        String bad = "QUOTE' OR 1=1 --";
        query("byName", () -> Search.byName(visit(null, "name", "lamp")), () -> Search.byName(visit(null, "name", bad)), "%lamp%");
        query("byColour", () -> Search.byColour(visit(null, "colour", "red", "material", "glass")), () -> Search.byColour(visit(null, "colour", bad, "material", bad)), "red", "glass");
        query("byMaker", () -> Search.byMaker(visit(null, "maker", "Vega", "country", "Spain")), () -> Search.byMaker(visit(null, "maker", bad, "country", bad)), "Vega", "Spain");
        query("byMaker", () -> Search.byMaker(visit(null, "maker", "Vega")), () -> Search.byMaker(visit(null, "maker", bad)), "Vega");
        query("byCode", () -> Search.byCode(visit(null, "code", " ln-204 ")), () -> Search.byCode(visit(null, "code", bad)), "LN-204");
        query("cheaper", () -> Search.cheaper(visit(null, "top", "50")), () -> Search.cheaper(visit(null, "top", bad)));
        query("sorted", () -> Search.sorted(visit(null, "order", "price")), () -> Search.sorted(visit(null, "order", bad)));
        texts.clear(); Search.sorted(visit(null, "order", "price"));
        if (!texts.get(0).contains("ORDER BY price")) say("Search.sorted was right, and now it does not sort by the price.");
    }

    static void papers() throws Exception {
        Path home = Papers.HOME;
        for (String f : List.of("photos/lamp.png", "manuals/lamp.txt", "logos/vega.png", "rules/en.txt", "rules/es.txt", "secret.png", "secret.txt")) {
            Files.createDirectories(home.resolve(f).getParent()); Files.writeString(home.resolve(f), f);
        }
        Files.createDirectories(home.resolve("photos-old")); Files.writeString(home.resolve("photos-old/plan.png"), "x");
        if (show("Papers.photo", () -> Papers.photo(visit(null, "name", "lamp.png"))) == null) say("Papers.photo does not give the photo of the lamp any more.");
        if (show("Papers.manual", () -> Papers.manual(visit(null, "thing", "lamp"))) == null) say("Papers.manual does not give the manual of the lamp any more.");
        if (show("Papers.logo", () -> Papers.logo(visit(null, "maker", "vega.png"))) == null) say("Papers.logo does not give the logo of Vega any more.");
        if (show("Papers.rules", () -> Papers.rules(visit(null, "language", "en"))) == null) say("Papers.rules was right, and now it does not give the rules.");
        for (String out : List.of("../secret", "....//secret", "..././secret", "../photos/../secret", "../photos-old/plan", home.resolve("secret").toString())) {
            if (show("Papers.photo", () -> Papers.photo(visit(null, "name", out + ".png"))) != null) say("Papers.photo still gives a file of another folder.");
            if (show("Papers.logo", () -> Papers.logo(visit(null, "maker", out + ".png"))) != null) say("Papers.logo still gives a file of another folder.");
            if (show("Papers.manual", () -> Papers.manual(visit(null, "thing", out))) != null) say("Papers.manual still gives a file of another folder.");
        }
    }

    static void html(String name, Object page, String wanted) {
        String p = (String) page;
        if (p.contains("<img") || p.contains("\" on")) say("Pages." + name + " still draws as HTML what somebody has written.");
        if (!p.contains(wanted)) say("Pages." + name + " does not show what it showed before: " + wanted);
    }

    static void pages() {
        String bad = "<img src=x onerror=1>\" onfocus=\"1";
        html("hello", show("Pages.hello", () -> Pages.hello(visit(null, "name", "Mia"))), "Hello, Mia");
        html("hello", show("Pages.hello", () -> Pages.hello(visit(null, "name", bad))), "&lt;img");
        html("box", show("Pages.box", () -> Pages.box(visit(null, "name", "lamp"))), "value=\"lamp\"");
        html("box", show("Pages.box", () -> Pages.box(visit(null, "name", bad))), "&lt;img");
        html("results", show("Pages.results", () -> Pages.results(visit(null, "name", bad), List.of("a", "b"))), "2 things");
        html("opinions", show("Pages.opinions", () -> Pages.opinions(List.of(Map.of("author", "Leo", "text", "Good lamp")))), "Leo: <q>Good lamp</q>");
        html("opinions", show("Pages.opinions", () -> Pages.opinions(List.of(Map.of("author", bad, "text", bad)))), "&lt;img");
        html("units", show("Pages.units", () -> Pages.units(visit(null, "units", "3"))), "cart: 3");
    }

    static void program(String name, Page page, String... wanted) {
        command = null; show("Jobs." + name, page);
        if (command == null) say("Jobs." + name + " does not start its program any more.");
        List<String> c = Arrays.asList(command);
        if (c.get(0).matches("(.*/)?(ba|da)?sh") || c.contains("-c")) say("Jobs." + name + " still starts a shell, and the shell reads what the visitor writes.");
        for (String w : wanted) if (!c.contains(w)) say("In Jobs." + name + ", this has to be a piece by itself: " + w);
    }

    static void jobs() {
        program("label", () -> Jobs.label(visit(null, "text", "Happy birthday; id")), "make-label", "--text", "Happy birthday; id");
        program("small", () -> Jobs.small(visit(null, "name", "lamp.png", "width", "200")), "resize", "--width", "200", "photos/lamp.png");
        program("print", () -> Jobs.print(visit(null, "number", "1042", "printer", "office")), "lp", "-d", "office", "invoices/1042.pdf");
    }

    static Map<String, String> order() {
        Map<String, String> order = new HashMap<>(Map.of("customer", "mia", "what", "ship lamp", "address", "Harbour Street 3", "status", "paid"));
        Orders.orders.clear(); Orders.orders.put("1042", order);
        return order;
    }

    static void orders() {
        Map<String, Page> of = new LinkedHashMap<>();
        for (String user : new String[] { "leo", null }) {
            of.put("see", () -> Orders.see(visit(user, "number", "1042")));
            of.put("cancel", () -> Orders.cancel(visit(user, "number", "1042")));
            of.put("address", () -> Orders.address(visit(user, "number", "1042", "address", "Other Street 9")));
            of.put("gift", () -> Orders.gift(visit(user, "number", "1042", "message", "hello")));
            for (String name : of.keySet()) {
                Map<String, String> order = order(), before = new HashMap<>(order);
                String said = "" + show("Orders." + name, of.get(name));
                if (!order.equals(before) || said.contains("Harbour")) say("In Orders." + name + ", " + (user == null ? "somebody who has not logged in" : "Leo") + " uses the order of Mia.");
            }
        }
        order();
        if (!("" + show("Orders.see", () -> Orders.see(visit("mia", "number", "1042")))).contains("Harbour")) say("Mia cannot see her own order any more.");
        if (!"changed".equals(show("Orders.address", () -> Orders.address(visit("mia", "number", "1042", "address", "Other Street 9"))))) say("Mia cannot change the address of her own order.");
        if (!"written".equals(show("Orders.gift", () -> Orders.gift(visit("mia", "number", "1042", "message", "hello"))))) say("Mia cannot write a note for her own order.");
        if (!"cancelled".equals(show("Orders.cancel", () -> Orders.cancel(visit("mia", "number", "1042"))))) say("Mia cannot cancel her own order.");
        for (String name : List.of("see", "cancel")) if (("" + show("Orders." + name, () -> name.equals("see") ? Orders.see(visit("mia", "number", "7")) : Orders.cancel(visit("mia", "number", "7")))).isEmpty()) say("Orders." + name + " does not say anything when there is no order.");
        if (!"cancelled".equals(show("Orders.track", () -> Orders.track(visit(null, "number", "1042"))))) say("Orders.track is for everybody, on purpose, and now it does not say how the order is going.");
    }

    static void codes() throws Exception {
        Codes.passwords.put("mia", "x");
        String yes = "" + show("Codes.forgot", () -> Codes.forgot(visit(null, "user", "mia")));
        if (mail.isEmpty() || !Codes.codes.containsKey("mia")) say("Mia has forgotten her password, and she does not receive any code.");
        if (!yes.equals("" + show("Codes.forgot", () -> Codes.forgot(visit(null, "user", "zoe"))))) say("Codes.forgot still tells a stranger who is a customer.");
        String code = Codes.codes.get("mia");
        if (!code.matches("[0-9]{6}")) say("The code that Mia receives does not have six digits: " + code);
        if ((boolean) show("Codes.isGood", () -> Codes.isGood(visit(null, "user", "mia", "code", "nothing")))) say("Codes.isGood says yes to any code.");
        if ((boolean) show("Codes.isGood", () -> Codes.isGood(visit(null, "user", "zoe", "code", "")))) say("Codes.isGood says yes to somebody who has not asked for any code.");
        if (!(boolean) show("Codes.isGood", () -> Codes.isGood(visit(null, "user", "mia", "code", code)))) say("Mia writes her code, and it is not good.");
        if ((boolean) show("Codes.isGood", () -> Codes.isGood(visit(null, "user", "mia", "code", code)))) say("The code of Mia is good a second time.");
        String text = Files.readString(Path.of(System.getProperty("src"), "Codes.java")).replaceAll("//.*|(?s:/\\*.*?\\*/)", "");
        if (text.matches("(?s).*\\b(new Random\\(|Math\\.random|ThreadLocalRandom).*")) say("Codes.newCode still uses a Random that somebody can predict.");
        if (!text.matches("(?s).*(SecureRandom|UUID\\.randomUUID).*")) say("Where do the digits of Codes.newCode come from? Nobody should be able to predict them.");
    }
}
