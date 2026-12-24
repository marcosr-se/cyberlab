T=http://localhost; S=/srv/site; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT; cd "$D" || exit 1
no() { echo "$*"; exit 1; }
login() { curl -s -m 10 -o /dev/null -c "$1" -d "user=$1&password=$2" $T/login; }
money() { curl -s -m 10 -b "$1" $T/account | grep -oE 'Money: <b>-?[0-9]+' | grep -oE '[-0-9]+$'; }
all() { echo $(($(money leo) + $(money nina))); }
use() { curl -s -m 30 -b "$1" -o /dev/null -d "code=$2" $T/voucher; }
# A new voucher each time. The first ones are Mia's: this never touches them.
next() { local n=$(cat /lab/next 2>/dev/null || echo 6); echo $((n < 1490 ? n + 1 : 6)) > /lab/next; code=$(sed -n "${n}p" $S/vouchers.csv | cut -d';' -f1); }
login leo leo-9Tq; login nina nina-2Xb
[ -n "$(money leo)" ] || no "The account page does not show the money of the customer. The shop must keep working."

# Normal use first
next; a=$(all); use leo $code
[ $(($(all) - a)) = 20 ] || no "A customer uses a new voucher of 20 euros and receives $(($(all) - a)). The shop must keep working."
use leo $code; use nina $code
[ $(($(all) - a)) = 20 ] || no "The same voucher works again a moment later."
next; one=$code; next; a=$(all)
use leo $one & use nina $code & wait
[ $(($(all) - a)) = 40 ] || no "Two customers use two DIFFERENT vouchers at the same time. Both must work, and only $((($(all) - a) / 20)) of them did."
next; one=$code; next; a=$(all)
use leo $one & use leo $code & wait
[ $(($(all) - a)) = 40 ] || no "One customer uses two DIFFERENT vouchers at the same time. Both must work, and only $((($(all) - a) / 20)) of them did."

# Then the same voucher, many times at once
for round in 1 2; do
  next; a=$(all)
  for i in 1 2 3 4 5 6; do use leo $code & use nina $code & done; wait
  got=$((($(all) - a) / 20))
  [ $got -gt 1 ] && no "I have sent the same voucher 12 times at the same time, and the shop has paid it $got times."
  [ $got = 1 ] || no "I have sent the same voucher 12 times at the same time, and the shop has not paid it even once. One of them must work."
done

# A window of a thousandth of a second is still a window. Here the bank answers at once, there is no network,
# and four customers use the same voucher at the same instant, thousands of times.
sed 's/Thread\.sleep([^)]*)/Thread.sleep(0)/; s|/var/log/site|.|g' $S/App.java > App.java
cat > Web.java <<'J'
import java.util.*;
public class Web {
    public interface Handler { Reply handle(Request request) throws Exception; }
    public static class Request {
        public final String method, path; public final Map<String, String> query, form, cookies; public String user = "-";
        Request(String m, String p, Map<String, String> f, Map<String, String> c) { method = m; path = p; query = new HashMap<>(); form = f; cookies = c; }
        public String header(String name) { return null; }
    }
    public static class Reply {
        public final int status; public final String body; public final Map<String, String> headers = new LinkedHashMap<>();
        public Reply(int s, String b) { status = s; body = b; }
        public Reply header(String n, String v) { headers.put(n, v); return this; }
    }
    static final Map<String, Handler> routes = new HashMap<>();
    public void get(String path, Handler h) { routes.put("GET " + path, h); }
    public void post(String path, Handler h) { routes.put("POST " + path, h); }
    public static Reply page(String title, String content) { return page(200, title, content); }
    public static Reply page(int status, String title, String content) { return new Reply(status, title + "\n" + content); }
    public static Reply redirect(String to) { return new Reply(302, "").header("Location", to); }
    public static String escape(String s) { return s; }
    public void start(int port) { }
}
J
cat > Trial.java <<'J'
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.atomic.*;
public class Trial {
    static final int CUSTOMERS = 4;
    static Web.Reply ask(String what, Map<String, String> form, String session) throws Exception {
        return Web.routes.get(what).handle(new Web.Request(what.split(" ")[0], what.split(" ")[1], new HashMap<>(form), new HashMap<>(Map.of("session", session))));
    }
    static String login(String user, String password) throws Exception {
        String cookie = ask("POST /login", Map.of("user", user, "password", password), "").headers.get("Set-Cookie");
        return cookie.substring(cookie.indexOf('=') + 1, cookie.indexOf(';'));
    }
    static long money(String session) throws Exception {
        return Long.parseLong(ask("GET /account", Map.of(), session).body.replaceAll("(?s).*?Money: <b>(-?\\d+).*", "$1"));
    }
    public static void main(String[] args) throws Exception {
        App.main(args);
        String[] who = { login("leo", "leo-9Tq"), login("nina", "nina-2Xb") };
        List<String> codes = Files.readAllLines(Path.of("vouchers.csv"));
        long before = money(who[0]) + money(who[1]), end = System.nanoTime() + 12_000_000_000L;
        AtomicLong here = new AtomicLong();
        AtomicInteger rounds = new AtomicInteger(codes.size());
        Thread[] crowd = new Thread[CUSTOMERS];
        for (int c = 0; c < CUSTOMERS; c++) {
            int me = c;
            (crowd[c] = new Thread(() -> {
                for (int round = 0; round < rounds.get(); round++) {
                    Map<String, String> form = Map.of("code", codes.get(round).split(";")[0]);
                    if (me == 0 && System.nanoTime() > end) rounds.compareAndSet(codes.size(), round + 2);
                    here.incrementAndGet();
                    for (int spin = 1; here.get() < (long) CUSTOMERS * (round + 1); spin++) if (spin % 2000 == 0) Thread.yield(); else Thread.onSpinWait();
                    try { ask("POST /voucher", form, who[me % 2]); } catch (Exception e) { }
                }
            })).start();
        }
        for (Thread t : crowd) t.join();
        System.out.println("rounds=" + rounds.get() + " paid=" + (money(who[0]) + money(who[1]) - before) / 20);
        System.exit(0);
    }
}
J
seq 100001 108000 | sed 's/.*/GIFT-&;20;-/' > vouchers.csv; printf 'station = x\nbank = x\n' > secrets.properties
mkdir out; javac -J-Xmx128m -nowarn -d out ./*.java < /dev/null > errors 2>&1 || no "Your App.java does not compile. Run restart-site and read the first error."
result=$(timeout 60 java -Xint -Xmx96m -cp out Trial < /dev/null 2> errors | grep rounds=) || no "Your App.java does not start in my trial: $(head -1 errors)"
rounds=$(echo "$result" | grep -oE 'rounds=[0-9]+' | cut -d= -f2); paid=$(echo "$result" | grep -oE 'paid=-?[0-9]+' | cut -d= -f2)
[ "$paid" -gt "$rounds" ] && no "Almost. With the slow bank I cannot do it any more, but the window is only smaller. I have repeated it with a bank that answers at once and four customers at the same instant: $rounds vouchers, and the shop has paid $paid times. To look and to write must be one single step."
[ "$paid" = "$rounds" ] || no "In a trial with $rounds vouchers and four customers at the same time, $((rounds - paid)) vouchers were never paid to anybody."
echo "Each voucher is paid once, also when many people use it at the same instant, and different vouchers do not disturb each other."
