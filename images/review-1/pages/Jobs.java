/** The programs that the shop starts. */
public class Jobs {

    /** /label?text=Happy birthday */
    static String label(Visit visit) {
        String text = visit.sent("text");
@label+        return Shop.run("make-label", "--text", text);
@label-        return Shop.run("sh", "-c", "make-label --text '" + text + "'");
    }

    /** /photo/small?name=lamp.png&width=200 */
    static String small(Visit visit) {
        String name = visit.sent("name");
        String width = visit.sent("width");
        if (!name.matches("[a-z]+[.]png")) return "that is not a photo";
@small+        return Shop.run("resize", "--width", width, "photos/" + name);
@small-        return Shop.run("bash", "-c", "resize --width " + width + " photos/" + name);
    }

    /** /invoice/print?number=1042&printer=office */
    static String print(Visit visit) {
        String number = visit.sent("number");
        String printer = visit.sent("printer");
        if (!number.matches("[0-9]{4}")) return "that is not an invoice";
@print+        return Shop.run("lp", "-d", printer, "invoices/" + number + ".pdf");
@print-        return Shop.run("sh", "-c", "lp -d " + printer + " invoices/" + number + ".pdf");
    }

    /** Every night, by the clock. Nobody asks for it. */
    static String backup() {
        return Shop.run("sh", "-c", "tar -cz orders | gpg --encrypt -r shop > backup.tgz.gpg");
    }
}
