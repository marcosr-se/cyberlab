import java.io.*;
import java.nio.file.*;

/** The notice of the shop window. Sara writes it on Friday, and keeps it in a file for Monday. */
public class Notice implements Serializable {
    private static final long serialVersionUID = 1;

    public final String text;

    public Notice(String text) { this.text = text; }

    /** Java calls this by itself when it builds a Notice again from its bytes. */
    private void readObject(ObjectInputStream in) throws IOException, ClassNotFoundException {
        in.defaultReadObject();
        Files.writeString(Path.of("/srv/site/window.txt"), text);       // on Monday, the notice goes back to the window
    }
}
