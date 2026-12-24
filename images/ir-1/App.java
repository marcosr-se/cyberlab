/** The shop of Lantern Supplies. */
public class App {
    static final int LAMP_PRICE = @PRICE@;

    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.get("/", q -> Web.page("Lantern Supplies", "<p>Lamp of the month: <b>" + LAMP_PRICE + " euros</b></p>\n<p><a href=\"/pay\">Pay</a></p>"));
        web.get("/pay", q -> Web.page("Payment", "<form><p><label>Card number <input name=\"card\"></label></p></form>"@EXTRA@));
        web.start(80);
    }
}
