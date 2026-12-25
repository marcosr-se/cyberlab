import java.util.*;
import java.util.regex.*;
import java.util.stream.Collectors;

/**
 * A small part of GraphQL: names, arguments with a text or a number, other names for the answers (a: order), and the questions about the schema.
 * It does not have variables or fragments. In a real program, use a library, such as graphql-java.
 */
public class Graph {

    /** Whoever knows the value of one field. The site writes it. */
    public interface Resolver { Object value(String type, Map<String, Object> from, String field, Map<String, Object> args) throws Exception; }

    /** One field of the question, with the ones that go inside. */
    public record Field(String alias, String name, Map<String, Object> args, List<Field> inside) { }

    /** A whole question. */
    public record Question(List<Field> fields) {
        /** How many fields it has, counting the ones that are inside of others. */
        public int size() { return size(fields); }
        /** How many levels: { me { name } } has two. */
        public int depth() { return depth(fields); }

        private static int size(List<Field> list) { return list.stream().mapToInt(f -> 1 + size(f.inside())).sum(); }
        private static int depth(List<Field> list) { return list.stream().mapToInt(f -> 1 + depth(f.inside())).max().orElse(0); }
    }

    // ---- The schema: "type Order { number: Int  customer: Customer }"

    private static final Pattern TYPE = Pattern.compile("type\\s+(\\w+)\\s*\\{(.*?)}", Pattern.DOTALL), LINE = Pattern.compile("(\\w+)\\s*(?:\\([^)]*\\))?\\s*:\\s*(\\[?)(\\w+)");
    private final Map<String, Map<String, String>> types = new LinkedHashMap<>();     // type → field → type of the answer
    private final Map<String, Object> about = new LinkedHashMap<>();
    private final Resolver resolver;

    public Graph(String schema, Resolver resolver) {
        this.resolver = resolver;
        Map<String, Set<String>> lists = new HashMap<>();
        for (Matcher t = TYPE.matcher(schema); t.find(); ) {
            Map<String, String> fields = new LinkedHashMap<>();
            for (Matcher f = LINE.matcher(t.group(2)); f.find(); ) {
                fields.put(f.group(1), f.group(3));
                if (!f.group(2).isEmpty()) lists.computeIfAbsent(t.group(1), k -> new HashSet<>()).add(f.group(1));
            }
            types.put(t.group(1), fields);
        }
        types.forEach((type, fields) -> about.put(type, object("name", type, "kind", "OBJECT", "fields", fields.entrySet().stream().map(f -> {
            Map<String, Object> one = object("name", f.getValue(), "kind", types.containsKey(f.getValue()) ? "OBJECT" : "SCALAR", "ofType", null);
            return object("name", f.getKey(), "type", lists.getOrDefault(type, Set.of()).contains(f.getKey()) ? object("name", null, "kind", "LIST", "ofType", one) : one);
        }).toList())));
    }

    private static Map<String, Object> object(Object... pairs) {
        Map<String, Object> map = new LinkedHashMap<>();
        for (int i = 0; i < pairs.length; i += 2) map.put((String) pairs[i], pairs[i + 1]);
        return map;
    }

    // ---- The answer

    /** The answer, in JSON. A field that is not in the schema is an error, and then nothing is answered. */
    public String answer(Question question) throws Exception {
        List<String> errors = new ArrayList<>();
        look("Query", question.fields(), errors);
        if (!errors.isEmpty()) return Docs.write(object("errors", errors.stream().map(e -> object("message", e)).toList()));
        return Docs.write(object("data", all("Query", Map.of(), question.fields())));
    }

    private void look(String type, List<Field> fields, List<String> errors) {
        for (Field f : fields) {
            if (f.name().startsWith("__")) continue;
            String next = types.get(type).get(f.name());
            if (next == null) errors.add("Cannot query field \"" + f.name() + "\" on type \"" + type + "\".");
            else if (types.containsKey(next) == f.inside().isEmpty()) errors.add(f.inside().isEmpty() ? "Field \"" + f.name() + "\" of type \"" + next + "\" must have a selection of subfields." : "Field \"" + f.name() + "\" must not have a selection, since type \"" + next + "\" has no subfields.");
            else look(next, f.inside(), errors);
        }
    }

    private Map<String, Object> all(String type, Map<String, Object> from, List<Field> fields) throws Exception {
        Map<String, Object> answer = new LinkedHashMap<>();
        for (Field f : fields) answer.put(f.alias(), switch (f.name()) {
            case "__typename" -> type;
            case "__schema" -> pick(object("types", new ArrayList<>(about.values()), "queryType", object("name", "Query")), f.inside());
            case "__type" -> pick(about.get("" + f.args().get("name")), f.inside());
            default -> dress(types.get(type).get(f.name()), resolver.value(type, from, f.name(), f.args()), f.inside());
        });
        return answer;
    }

    @SuppressWarnings("unchecked")
    private Object dress(String type, Object value, List<Field> inside) throws Exception {
        if (value == null || !types.containsKey(type)) return value;
        if (value instanceof List<?> list) { List<Object> out = new ArrayList<>(); for (Object one : list) out.add(dress(type, one, inside)); return out; }
        return all(type, (Map<String, Object>) value, inside);
    }

    private static Object pick(Object value, List<Field> inside) {
        if (value instanceof List<?> list) return list.stream().map(one -> pick(one, inside)).toList();
        if (!(value instanceof Map<?, ?> map)) return value;
        Map<String, Object> out = new LinkedHashMap<>();
        for (Field f : inside) out.put(f.alias(), pick(map.get(f.name()), f.inside()));
        return out;
    }

    // ---- Reading a question

    private static final Pattern WORD = Pattern.compile("\\s*(?:#[^\n]*\n\\s*)*,?\\s*(\"(?:[^\"\\\\]|\\\\.)*\"|-?[0-9]+|\\w+|[{}():]|$|.)", Pattern.DOTALL);

    /** From the body of a request, {"query":"{ me { name } }"}, to a question. */
    public static Question read(String body) {
        if (!(Docs.object(body).get("query") instanceof String text)) throw new IllegalArgumentException("there is no query");
        Deque<String> words = new ArrayDeque<>();
        Matcher m = WORD.matcher(text);
        for (int at = 0; m.find(at) && !m.group(1).isEmpty(); at = m.end()) words.add(m.group(1));
        if ("query".equals(words.peek())) { words.poll(); if (!"{".equals(words.peek())) words.poll(); }
        List<Field> fields = fields(words, 0);
        if (!words.isEmpty()) throw new IllegalArgumentException("something is left at the end");
        return new Question(fields);
    }

    private static List<Field> fields(Deque<String> words, int depth) {
        if (depth > 100) throw new IllegalArgumentException("too deep");
        eat(words, "{");
        List<Field> list = new ArrayList<>();
        while (!"}".equals(words.peek())) {
            String alias = name(words), name = alias;
            if (":".equals(words.peek())) { words.poll(); name = name(words); }
            Map<String, Object> args = new LinkedHashMap<>();
            if ("(".equals(words.peek())) {
                for (words.poll(); !")".equals(words.peek()); ) { String arg = name(words); eat(words, ":"); args.put(arg, value(words)); }
                words.poll();
            }
            list.add(new Field(alias, name, args, "{".equals(words.peek()) ? fields(words, depth + 1) : List.of()));
        }
        words.poll();
        return list;
    }

    private static void eat(Deque<String> words, String wanted) { String w = words.poll(); if (!wanted.equals(w)) throw new IllegalArgumentException("I was waiting for " + wanted + ", and I found " + w); }

    private static String name(Deque<String> words) {
        String w = words.poll();
        if (w == null || !w.matches("[A-Za-z_]\\w*")) throw new IllegalArgumentException("that is not a name: " + w);
        return w;
    }

    private static Object value(Deque<String> words) {
        String w = words.poll();
        if (w == null || !w.matches("(?s)\".*\"|-?[0-9]{1,18}")) throw new IllegalArgumentException("only a text or a number: " + w);
        return Docs.read(w);
    }
}
