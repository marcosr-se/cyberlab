import java.util.*;

/** The tools that all the pages use. They have been looked at already, and they are right. */
public class Shop {

    public interface Tools {
        List<Map<String, String>> ask(String sql, Object... values);
        String run(String... command);
        void email(String user, String text);
    }

    public static Tools tools;

    /** Asks the database. Each ? of the text receives one of the values, and a value is never read as SQL. */
    public static List<Map<String, String>> ask(String sql, Object... values) { return tools.ask(sql, values); }

    /** Starts a program. The first text is its name, and each of the others is one piece. There is no shell. */
    public static String run(String... command) { return tools.run(command); }

    public static void email(String user, String text) { tools.email(user, text); }

    /** Turns a text into harmless text for a page. */
    public static String escape(String s) {
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }
}
