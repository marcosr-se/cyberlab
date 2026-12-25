import java.util.Map;

/** Somebody asks for a page. */
public class Visit {

    /** Who has logged in, or null. The visitor cannot choose it: it comes from the session. */
    public final String user;

    private final Map<String, String> sent;

    public Visit(String user, Map<String, String> sent) { this.user = user; this.sent = sent; }

    /** Something that the visitor has written. It can be anything, and it is never null. */
    public String sent(String name) { return sent.getOrDefault(name, ""); }
}
