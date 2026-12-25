import java.io.*;
import java.util.Base64;

/** Writes the files of the old shop. Make order WHAT NUMBER PRICE | Make notice TEXT | Make hours TEXT */
public class Make {
    public static void main(String[] args) throws IOException {
        Object thing = args[0].equals("order") ? new Order(args[1], Integer.parseInt(args[2]), Integer.parseInt(args[3])) : args[0].equals("hours") ? new Hours(args[1]) : new Notice(args[1]);
        ByteArrayOutputStream bytes = new ByteArrayOutputStream();
        try (ObjectOutputStream out = new ObjectOutputStream(bytes)) { out.writeObject(thing); }
        System.out.write(bytes.toByteArray()); System.out.flush();
    }
}
