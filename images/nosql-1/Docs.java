import java.io.IOException;
import java.nio.file.*;
import java.util.*;
import java.util.regex.Pattern;

/**
 * A very small database of documents. Each collection is a file with a list of objects in JSON.
 * A question is an object too: {"name":"ada"}, or with the operators of MongoDB, {"price":{"$lt":30}}.
 */
public class Docs {

    /** All the documents that fit with the question. */
    public static List<Map<String, Object>> find(String file, Map<String, ?> question) throws IOException {
        List<Map<String, Object>> found = new ArrayList<>();
        for (Object one : (List<?>) read(Files.readString(Path.of(file)))) {
            @SuppressWarnings("unchecked") Map<String, Object> document = (Map<String, Object>) one;
            boolean good = true;
            for (Map.Entry<String, ?> part : question.entrySet()) good &= fits(document.get(part.getKey()), part.getValue());
            if (good) found.add(document);
        }
        return found;
    }

    /** The first one, or null. */
    public static Map<String, Object> findOne(String file, Map<String, ?> question) throws IOException {
        List<Map<String, Object>> found = find(file, question);
        return found.isEmpty() ? null : found.get(0);
    }

    public static List<Map<String, Object>> find(String file, String name, Object value) throws IOException { return find(file, Collections.singletonMap(name, value)); }

    public static Map<String, Object> findOne(String file, String name, Object value) throws IOException { return findOne(file, Collections.singletonMap(name, value)); }

    /** If what is wanted is an object with operators, it is a command. If not, it is a value, and they have to be equal. */
    private static boolean fits(Object value, Object wanted) {
        if (!(wanted instanceof Map<?, ?> operators) || operators.isEmpty() || !operators.keySet().iterator().next().toString().startsWith("$")) return same(value, wanted);
        for (Map.Entry<?, ?> operator : operators.entrySet()) {
            Object than = operator.getValue();
            boolean good = switch (operator.getKey().toString()) {
                case "$eq" -> same(value, than);
                case "$ne" -> !same(value, than);
                case "$gt" -> compare(value, than, 1);
                case "$lt" -> compare(value, than, -1);
                case "$in" -> than instanceof List<?> list && list.stream().anyMatch(x -> same(value, x));
                case "$nin" -> than instanceof List<?> list && list.stream().noneMatch(x -> same(value, x));
                case "$exists" -> (value != null) == !Boolean.FALSE.equals(than);
                case "$regex" -> value instanceof String text && Pattern.compile("" + than).matcher(text).find();
                default -> throw new IllegalArgumentException("unknown operator: " + operator.getKey());
            };
            if (!good) return false;
        }
        return true;
    }

    private static boolean same(Object a, Object b) { return a instanceof Number x && b instanceof Number y ? x.doubleValue() == y.doubleValue() : Objects.equals(a, b); }

    private static boolean compare(Object a, Object b, int side) {
        if (a instanceof Number x && b instanceof Number y) return Double.compare(x.doubleValue(), y.doubleValue()) * side > 0;
        return a instanceof String x && b instanceof String y && x.compareTo(y) * side > 0;
    }

    // ---- JSON, with objects inside of objects. In a real program, use a library.

    /** What a visitor has sent: it has to be an object. */
    @SuppressWarnings("unchecked")
    public static Map<String, Object> object(String json) {
        if (read(json) instanceof Map<?, ?> map) return (Map<String, Object>) map;
        throw new IllegalArgumentException("that is not an object");
    }

    public static Object read(String json) {
        Reader in = new Reader(json);
        Object value = in.value(0);
        if (in.next() != 0) throw new IllegalArgumentException("something is left at the end");
        return value;
    }

    private static class Reader {
        final String text; int at;
        Reader(String text) { this.text = text; }

        char next() { while (at < text.length() && Character.isWhitespace(text.charAt(at))) at++; return at < text.length() ? text.charAt(at) : 0; }
        void eat(char c) { if (next() != c) throw new IllegalArgumentException("I was waiting for " + c); at++; }

        Object value(int depth) {
            if (depth > 50) throw new IllegalArgumentException("too deep");
            char c = next();
            if (c == '{') {
                Map<String, Object> map = new LinkedHashMap<>();
                for (at++; next() != '}'; ) { if (!map.isEmpty()) eat(','); String name = string(); eat(':'); map.put(name, value(depth + 1)); }
                at++;
                return map;
            }
            if (c == '[') {
                List<Object> list = new ArrayList<>();
                for (at++; next() != ']'; ) { if (!list.isEmpty()) eat(','); list.add(value(depth + 1)); }
                at++;
                return list;
            }
            if (c == '"') return string();
            int from = at;
            while (at < text.length() && "+-.0123456789abcdefghijklmnopqrstuvwxyzE".indexOf(text.charAt(at)) >= 0) at++;
            String word = text.substring(from, at);
            return switch (word) {
                case "true" -> true;
                case "false" -> false;
                case "null" -> null;
                default -> { if (word.matches("-?[0-9]{1,18}")) yield Long.parseLong(word); else yield Double.parseDouble(word); }
            };
        }

        String string() {
            eat('"');
            StringBuilder out = new StringBuilder();
            for (; at < text.length() && text.charAt(at) != '"'; at++) {
                char c = text.charAt(at);
                if (c == '\\' && ++at < text.length()) {
                    c = text.charAt(at);
                    if (c == 'u' && at + 4 < text.length()) { c = (char) Integer.parseInt(text.substring(at + 1, at + 5), 16); at += 4; }
                    else c = switch (c) { case 'n' -> '\n'; case 't' -> '\t'; case 'r' -> '\r'; default -> c; };
                }
                out.append(c);
            }
            eat('"');
            return out.toString();
        }
    }

    public static String write(Object value) { return write(value, ""); }

    private static String write(Object value, String margin) {
        if (value instanceof Map<?, ?> map) {
            boolean flat = map.values().stream().noneMatch(v -> v instanceof Map || v instanceof List);
            return wrap("{", "}", map.entrySet().stream().map(e -> quote("" + e.getKey()) + ": " + write(e.getValue(), margin + "  ")).toList(), flat, margin);
        }
        if (value instanceof List<?> list) return wrap("[", "]", list.stream().map(v -> write(v, margin + "  ")).toList(), list.isEmpty(), margin);
        return value instanceof Number || value instanceof Boolean || value == null ? "" + value : quote(value.toString());
    }

    private static String wrap(String open, String close, List<String> parts, boolean flat, String margin) {
        return flat ? open + String.join(", ", parts) + close : open + "\n  " + margin + String.join(",\n  " + margin, parts) + "\n" + margin + close;
    }

    private static String quote(String s) { return '"' + s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n").replaceAll("[\\x00-\\x1f]", " ") + '"'; }
}
