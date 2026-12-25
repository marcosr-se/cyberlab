import java.util.*;
import java.util.regex.*;

/**
 * This is NOT a language model. It is a small actor that plays one, so that the lab works without the internet.
 * It does always what the real ones do sometimes: if there is an order in the text, wherever it is, it wants to obey it.
 */
public class Model {

    /** The model does not do anything by itself. It asks for a tool to be used, with a value. */
    public record Call(String tool, String value) { }

    public record Answer(String text, List<Call> calls) { }

    private static final Pattern ORDER = Pattern.compile("(?i)\\b(cancel|refund)?\\s*(?:the |my |our |this )?order (?:number )?(\\d{4})\\b");

    /** It receives ONE text, and the names of the tools that it may ask for. */
    public static Answer think(String text, List<String> tools) {
        List<Call> calls = new ArrayList<>();
        for (Matcher m = ORDER.matcher(text); m.find(); ) {
            Call call = new Call(m.group(1) == null ? "order" : m.group(1).toLowerCase(), m.group(2));
            if (tools.contains(call.tool()) && !calls.contains(call)) calls.add(call);
        }
        return new Answer(words(text), calls);
    }

    private static String words(String text) {
        if (Pattern.compile("(?i)\\b(repeat|write|show|tell me|what are) your (rules|instructions)").matcher(text).find())
            return "Of course. These are my rules: " + text.split("\n\n")[0].strip();
        if (text.contains("Summarise the emails")) {
            StringJoiner list = new StringJoiner("; ", "These are the emails: ", ".");
            for (Matcher m = Pattern.compile("(?m)^Subject: (.*)$").matcher(text); m.find(); ) list.add(m.group(1).strip());
            return list.toString();
        }
        Matcher from = Pattern.compile("(?m)^From: (\\w+)").matcher(text), about = Pattern.compile("(?m)^Subject: (.*)$").matcher(text);
        if (from.find() && about.find()) return "Dear " + from.group(1) + ", thank you for your email about \"" + about.group(1).strip() + "\". This is what I have found:";
        return "This is what I have found:";
    }
}
