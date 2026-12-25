import java.io.*;
import java.nio.file.*;

/** The board of the workshop. It is kept in a file at night, and it goes back to its place in the morning. */
public class Board implements Serializable {
    private static final long serialVersionUID = 1;

    public final String text;

    public Board(String text) { this.text = text; }

    private void readObject(ObjectInputStream in) throws IOException, ClassNotFoundException {
        in.defaultReadObject();
        Files.writeString(Path.of("/srv/site/board.txt"), text);
    }
}
