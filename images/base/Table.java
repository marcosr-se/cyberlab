import java.io.IOException;
import java.nio.file.*;
import java.util.*;

/** A table in a file: the first line has the names of the columns, and each of the others is a row. */
public class Table {

    public static synchronized List<Map<String, String>> read(String file) throws IOException {
        List<String> lines = Files.readAllLines(Path.of(file));
        String[] names = lines.get(0).split(",");
        List<Map<String, String>> rows = new ArrayList<>();
        for (String line : lines.subList(1, lines.size())) {
            String[] values = line.split(",", -1);
            Map<String, String> row = new LinkedHashMap<>();
            for (int i = 0; i < names.length; i++) row.put(names[i], i < values.length ? values[i] : "");
            rows.add(row);
        }
        return rows;
    }

    /** The first row that has that value in that column, or null. */
    public static Map<String, String> find(String file, String column, String value) throws IOException {
        for (Map<String, String> row : read(file)) if (row.get(column).equals(value)) return row;
        return null;
    }

    /** Writes the new values of the row that has that value in that column. */
    public static synchronized void change(String file, String column, String value, Map<String, String> now) throws IOException {
        List<Map<String, String>> rows = read(file);
        List<String> names = List.of(Files.readAllLines(Path.of(file)).get(0).split(",")), lines = new ArrayList<>(List.of(String.join(",", names)));
        for (Map<String, String> row : rows) {
            Map<String, String> from = row.get(column).equals(value) ? now : row;
            lines.add(String.join(",", names.stream().map(n -> from.getOrDefault(n, "").replaceAll("[,\r\n]", " ")).toList()));
        }
        Files.write(Path.of(file), lines);
    }
}
