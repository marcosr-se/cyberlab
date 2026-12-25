import java.io.InputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.*;
import java.util.stream.Collectors;

/** Asks PHP to make a page, and gives the visitor what it has made. Web servers do it in this way since the nineties: it is called CGI. */
public class Php {

    public static Web.Reply run(String file, Web.Request request) throws Exception {
        ProcessBuilder php = new ProcessBuilder("php-cgi").redirectError(ProcessBuilder.Redirect.INHERIT);   // what fails goes to error.log
        php.environment().putAll(Map.of(
            "GATEWAY_INTERFACE", "CGI/1.1", "REDIRECT_STATUS", "200", "REQUEST_METHOD", "GET",
            "SCRIPT_FILENAME", Path.of(file).toAbsolutePath().toString(),
            "QUERY_STRING", request.query.entrySet().stream().map(e -> code(e.getKey()) + "=" + code(e.getValue())).collect(Collectors.joining("&"))));
        Process process = php.start();
        process.getOutputStream().close();
        String all;
        try (InputStream in = process.getInputStream()) { all = new String(in.readAllBytes(), StandardCharsets.UTF_8); }
        String[] part = all.split("\r?\n\r?\n", 2);     // first the headers, then an empty line and the page
        int status = 200;
        for (String header : part[0].split("\r?\n")) if (header.startsWith("Status: ")) status = Integer.parseInt(header.substring(8, 11));
        return new Web.Reply(status, part.length > 1 && !part[1].isBlank() ? part[1] : "<h1>" + status + "</h1>\n");
    }

    private static String code(String text) { return URLEncoder.encode(text, StandardCharsets.UTF_8); }
}
