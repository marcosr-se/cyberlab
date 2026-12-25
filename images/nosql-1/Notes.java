import java.nio.file.*;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.*;
import java.util.stream.Collectors;

/** Writes the shape of each request, and never what it says: when, who, which door, its shape, and the status. */
public class Notes {

    /** Puts a note after a page. If the page does not understand the request, it answers 400. */
    public static Web.Handler noted(Web.Handler page) {
        return request -> {
            Web.Reply reply;
            try { reply = page.handle(request); }
            catch (IllegalArgumentException e) { reply = Web.json(400, Docs.write(Map.of("error", "we do not understand that: " + e.getMessage()))); }
            String line = String.join(" ", Instant.now().truncatedTo(ChronoUnit.SECONDS).toString(), request.address, request.path, shape(request), "" + reply.status) + "\n";
            Files.writeString(Path.of("/var/log/site/shapes.log"), line, StandardOpenOption.CREATE, StandardOpenOption.APPEND);
            return reply;
        };
    }

    private static String shape(Web.Request request) {
        try {
            if (request.path.equals("/graphql")) { Graph.Question q = Graph.read(request.text); return "fields:" + q.size() + ",depth:" + q.depth(); }
            return Docs.object(request.text).entrySet().stream().limit(9).map(e -> e.getKey().replaceAll("[^A-Za-z]", "?") + ":" + kind(e.getValue())).collect(Collectors.joining(","));
        } catch (IllegalArgumentException e) { return "-"; }
    }

    private static String kind(Object value) {
        return value == null ? "null" : value instanceof String ? "text" : value instanceof Number ? "number" : value instanceof Boolean ? "boolean" : value instanceof List ? "list" : "object";
    }
}
