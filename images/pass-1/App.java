import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.*;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

/** The door of Lantern Supplies: people register and log in. */
public class App {

    static final Path FILE = Path.of("users.txt");
    static final Map<String, String> users = new LinkedHashMap<>();   // name -> record, as in the file

    public static void main(String[] args) throws Exception {
        for (String line : Files.readAllLines(FILE)) {
            String[] part = line.split(":", 2);
            users.put(part[0], part[1]);
        }
        Web web = new Web();
        web.get("/", App::home);
        web.post("/register", App::register);
        web.post("/login", App::login);
        web.start(80);
    }

    static Web.Reply home(Web.Request request) {
        return Web.page("Lantern Supplies", form("/login", "Log in") + form("/register", "Register"));
    }

    static Web.Reply register(Web.Request request) throws Exception {
        String user = request.form.getOrDefault("user", "");
        String password = request.form.getOrDefault("password", "");
        if (!user.matches("[a-z0-9-]{2,30}")) return Web.page(400, "A name has small letters, numbers and dashes", BACK);
        if (password.length() < 8) return Web.page(400, "A password has 8 characters or more", BACK);
        if (recordOf(user) != null) return Web.page(409, "Somebody already has that name", BACK);

        keep(user, Fast.record(password));
        return Web.page("Welcome, " + user, "<p>Now you can log in.</p>" + BACK);
    }

    static Web.Reply login(Web.Request request) throws Exception {
        String user = request.form.getOrDefault("user", "");
        String password = request.form.getOrDefault("password", "");
        String record = recordOf(user);
        if (record == null || !fits(password, record)) return Web.page(401, "Wrong user or password", BACK);

        return Web.page("Hello, " + user, "<p>You are logged in.</p>" + BACK);
    }

    /** Is this the password of that record? */
    static boolean fits(String password, String record) throws Exception {
        return Fast.matches(password, record);
    }

    /** SHA-256 with nothing else: how the shop has always kept the passwords. */
    static class Fast {
        static String record(String password) throws Exception {
            byte[] text = password.getBytes(StandardCharsets.UTF_8);
            return hex(MessageDigest.getInstance("SHA-256").digest(text));
        }

        static boolean matches(String password, String record) throws Exception {
            return record(password).equals(record);
        }
    }

    /** PBKDF2 with a salt. Somebody started this class and did not finish it. */
    static class Slow {
        static final int ROUNDS = 1;       // GAP 1: one round is not slow

        static String record(String password) throws Exception {
            byte[] salt = new byte[16];
            // GAP 2: now the salt is sixteen zeros, the same for everybody
            byte[] hash = hash(password, salt, ROUNDS);
            return "pbkdf2:" + ROUNDS + ":" + hex(salt) + ":" + hex(hash);
        }

        static boolean matches(String password, String record) throws Exception {
            String[] part = record.split(":");       // "pbkdf2", rounds, salt, hash
            byte[] kept = bytes(part[3]);
            byte[] now = hash(password, bytes(part[2]), Integer.parseInt(part[1]));
            return false;                  // GAP 3: compare them
        }

        static byte[] hash(String password, byte[] salt, int rounds) throws Exception {
            PBEKeySpec work = new PBEKeySpec(password.toCharArray(), salt, rounds, 256);
            return SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(work).getEncoded();
        }
    }

    // ---- small things ----

    /** The record of that user, or null if there is nobody with that name. */
    static synchronized String recordOf(String user) { return users.get(user); }

    /** Writes the record of a user in the file, in the place of the one that was there. */
    static synchronized void keep(String user, String record) throws Exception {
        users.put(user, record);
        StringBuilder all = new StringBuilder();
        users.forEach((name, r) -> all.append(name).append(":").append(r).append("\n"));
        Files.writeString(FILE, all);
    }

    static String hex(byte[] data) { return HexFormat.of().formatHex(data); }

    static byte[] bytes(String hex) { return HexFormat.of().parseHex(hex); }

    static final String BACK = "<p><a href=\"/\">Back</a></p>";

    static String form(String page, String button) {
        return """
            <h2>%s</h2>
            <form method="post" action="%s">
              <p><label>User <input name="user"></label></p>
              <p><label>Password <input name="password" type="password"></label></p>
              <button>%s</button>
            </form>""".formatted(button, page, button);
    }
}
