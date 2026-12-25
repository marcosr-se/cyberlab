import java.util.Map;
import java.util.regex.*;

/** A very small template engine: it fills the gaps of a text. A gap is a name, {{to}}, or a sum, {{2 + 3}} or {{2 * 3}}. */
public class Template {
    private static final Pattern GAP = Pattern.compile("\\{\\{(.*?)}}"), SUM = Pattern.compile("([0-9]{1,9}) *([+*]) *([0-9]{1,9})");

    public static String fill(String template, Map<String, ?> values) {
        return GAP.matcher(template).replaceAll(gap -> Matcher.quoteReplacement(work(gap.group(1).strip(), values)));
    }

    private static String work(String inside, Map<String, ?> values) {
        Matcher sum = SUM.matcher(inside);
        if (sum.matches()) {
            long a = Long.parseLong(sum.group(1)), b = Long.parseLong(sum.group(3));
            return "" + (sum.group(2).equals("+") ? a + b : a * b);
        }
        Object value = values.get(inside);
        return value == null ? "" : value.toString();   // a gap that nobody fills stays empty
    }
}
