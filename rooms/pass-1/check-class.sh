# Tries the class Slow alone, without the website.
S=/srv/site/App.java
d=$(mktemp -d); cd "$d"
cat > Probe.java <<'T'
import java.util.*;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

class Probe {
    static void no(String why) { System.out.println(why); System.exit(1); }

    public static void main(String[] args) throws Exception {
        long start = System.nanoTime();
        String one = App.Slow.record("boat-42-lamp"), two = App.Slow.record("boat-42-lamp");
        double seconds = (System.nanoTime() - start) / 2e9;
        String[] a = one.split(":"), b = two.split(":");
        if (a.length != 4 || !a[0].equals("pbkdf2") || !a[1].matches("\\d+") || !a[2].matches("([0-9a-fA-F]{2})*"))
            no("The record has lost its form. It has to be pbkdf2:rounds:salt:hash, and yours is " + one);
        if (Integer.parseInt(a[1]) < 100_000) no("Gap 1: " + a[1] + " rounds are too few. Here, 100000 or more.");
        if (seconds > 5) no("Gap 1: with " + a[1] + " rounds, one login takes " + Math.round(seconds) + " seconds on this machine. Nobody will wait so long: choose fewer.");
        if (a[2].matches("0*")) no("Gap 2: the salt is still full of zeros.");
        if (a[2].length() < 16) no("Gap 2: the salt is too short. Keep the 16 bytes.");
        if (a[2].equals(b[2])) no("Gap 2: two records have the same salt. It has to be a new one each time.");
        PBEKeySpec work = new PBEKeySpec("boat-42-lamp".toCharArray(), HexFormat.of().parseHex(a[2]), Integer.parseInt(a[1]), a[3].length() * 4);
        byte[] real = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(work).getEncoded();
        if (a[3].length() < 40 || !HexFormat.of().formatHex(real).equalsIgnoreCase(a[3]))
            no("Something is wrong in Slow.record: the hash that it writes does not belong to that password, salt and number of rounds.");
        if (!App.Slow.matches("boat-42-lamp", one)) no("Gap 3: the right password is refused.");
        for (String wrong : List.of("boat-42-lam", "boat-42-lamp1", "Boat-42-lamp", "x", one, a[3]))
            if (App.Slow.matches(wrong, one)) no("Gap 3: a wrong password is accepted.");
        // A record made with another number of rounds, from before or from after, must still work.
        PBEKeySpec other = new PBEKeySpec("boat".toCharArray(), new byte[] { 1, 2, 3, 4, 5, 6, 7, 8 }, 1234, 256);
        String old = "pbkdf2:1234:0102030405060708:" + HexFormat.of().formatHex(SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(other).getEncoded());
        if (!App.Slow.matches("boat", old)) no("Slow.matches has to use the rounds and the salt that are written in the record, and not other ones.");
    }
}
T
unset JAVA_TOOL_OPTIONS
javac -d out -cp /usr/local/lib/lab $S > err 2>&1 || { echo "App.java does not compile:"; grep -m1 -A2 'error:' err | sed 's|^.*/App.java|App.java|'; exit 1; }
javac -d out -cp out:/usr/local/lib/lab Probe.java > err 2>&1 || { echo "I cannot find Slow.record(password) and Slow.matches(password, record) in App.java. Keep their names."; exit 1; }
java -cp out:/usr/local/lib/lab Probe 2> err || { [ -s err ] && { echo "The class Slow stops with an error:"; head -1 err; }; exit 1; }
code=$(sed 's|//.*||; /^import /d' $S)
echo "$code" | grep -q SecureRandom || { echo "Gap 2: the salts are different, but an ordinary Random can be predicted. Use SecureRandom."; exit 1; }
echo "$code" | grep -q 'isEqual' || { echo "Gap 3: it works, but the comparison stops at the first difference. Use the one that always reads everything."; exit 1; }
echo "The class Slow is finished: a new salt each time, enough rounds, and it knows right from wrong."
