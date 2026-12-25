import java.io.Serializable;

/** An order that a customer keeps for another day. Serializable: Java knows how to turn it into bytes, and back. */
public class Order implements Serializable {
    private static final long serialVersionUID = 1;

    public final String what;
    public final int number;
    public final int price;

    public Order(String what, int number, int price) { this.what = what; this.number = number; this.price = price; }
}
