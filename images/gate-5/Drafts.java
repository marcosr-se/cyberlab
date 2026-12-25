import java.io.*;

/** Writes files for the tests. Drafts draft WHAT PROBLEM | Drafts board TEXT */
public class Drafts {
    public static void main(String[] args) throws IOException {
        ObjectOutputStream out = new ObjectOutputStream(System.out);
        out.writeObject(args[0].equals("draft") ? new Draft(args[1], args[2]) : new Board(args[1]));
        out.flush();
    }
}
