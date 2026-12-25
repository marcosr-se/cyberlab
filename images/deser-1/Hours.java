import java.io.*;
import java.nio.file.*;

/** The opening hours. They change in summer and in winter, and somebody keeps them in a file for that day. */
public class Hours implements Serializable {
    private static final long serialVersionUID = 1;

    public final String text;

    public Hours(String text) { this.text = text; }

    /** Java calls this by itself when it builds the Hours again from its bytes. */
    private void readObject(ObjectInputStream in) throws IOException, ClassNotFoundException {
        in.defaultReadObject();
        Files.writeString(Path.of("/srv/site/hours.txt"), text);       // that day, the new hours appear in the page
    }
}
