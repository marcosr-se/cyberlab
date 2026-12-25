import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.Base64;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

/** Signs a card with the secret that is in a file. Card FILE HEADER TEXT */
public class Card {
    public static void main(String[] args) throws Exception {
        String first = pack(args[1].getBytes(StandardCharsets.UTF_8)) + "." + pack(args[2].getBytes(StandardCharsets.UTF_8));
        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(Files.readString(Path.of(args[0])).strip().getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
        System.out.println(first + "." + pack(mac.doFinal(first.getBytes(StandardCharsets.UTF_8))));
    }

    static String pack(byte[] data) { return Base64.getUrlEncoder().withoutPadding().encodeToString(data); }
}
