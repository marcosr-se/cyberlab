import java.util.*;
import java.util.regex.*;

/** Reads and writes a simple JSON: only names with a text or a number. In a real program, use a library. */
public class Json {
    private static final Pattern PAIR = Pattern.compile("\"((?:[^\"\\\\]|\\\\.)*)\"\\s*:\\s*(?:\"((?:[^\"\\\\]|\\\\.)*)\"|(-?[0-9]+))");

    public static Map<String, String> read(String text) {
        Map<String, String> found = new LinkedHashMap<>();
        for (Matcher m = PAIR.matcher(text); m.find(); ) found.put(plain(m.group(1)), m.group(2) != null ? plain(m.group(2)) : m.group(3));
        return found;
    }

    public static String write(Map<String, ?> pairs) {
        StringJoiner out = new StringJoiner(",", "{", "}");
        pairs.forEach((name, value) -> out.add(quote(name) + ":" + (value instanceof Number ? value : quote("" + value))));
        return out.toString();
    }

    private static String quote(String s) { return '"' + s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n").replaceAll("[\\x00-\\x1f]", " ") + '"'; }

    private static String plain(String s) { return s.replace("\\n", "\n").replaceAll("\\\\(.)", "$1"); }
}
