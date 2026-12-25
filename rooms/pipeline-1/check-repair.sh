shop=/home/student/shop; d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
cd $shop || { echo "I cannot find ~/shop."; exit 1; }
[ -z "$(git status --porcelain -- src)" ] || { echo "There are changes in src that are not in a commit yet. Look with git status."; exit 1; }
cat > "$d/Ask.java" <<'J'
import com.sun.net.httpserver.*;
import java.io.*;
import java.net.*;
/** Asks one page of the shop, without a network, and prints the status and the text. */
public class Ask extends HttpExchange {
    final Headers in = new Headers(), out = new Headers(); final String uri;
    Ask(String uri) { this.uri = uri; }
    public static void main(String[] a) throws Exception {
        Web.Request q = new Web.Request(new Ask(a[1]));
        Web.Reply r = switch (a[0]) { case "Orders" -> Orders.order(q); case "Stock" -> Stock.stock(q); case "Payments" -> Payments.pay(q); default -> Returns.returns(q); };
        System.out.println(r.status + " " + new String(r.body, java.nio.charset.StandardCharsets.UTF_8));
    }
    public Headers getRequestHeaders() { return in; }
    public Headers getResponseHeaders() { return out; }
    public URI getRequestURI() { return URI.create(uri); }
    public String getRequestMethod() { return "GET"; }
    public HttpContext getHttpContext() { return null; }
    public void close() { }
    public InputStream getRequestBody() { return new ByteArrayInputStream(new byte[0]); }
    public OutputStream getResponseBody() { return new ByteArrayOutputStream(); }
    public void sendResponseHeaders(int code, long length) { }
    public InetSocketAddress getRemoteAddress() { return new InetSocketAddress(0); }
    public int getResponseCode() { return 200; }
    public InetSocketAddress getLocalAddress() { return new InetSocketAddress(0); }
    public String getProtocol() { return "HTTP/1.1"; }
    public Object getAttribute(String name) { return null; }
    public void setAttribute(String name, Object value) { }
    public void setStreams(InputStream i, OutputStream o) { }
    public HttpPrincipal getPrincipal() { return null; }
}
J
javac -d "$d/out" -cp /usr/local/lib/lab src/*.java "$d/Ask.java" 2> "$d/err" || { echo "The shop does not compile:"; grep -v JAVA_TOOL "$d/err" | sed "s|$d/||" | head -4; exit 1; }
ask() { (cd "$1" && java -XX:TieredStopAtLevel=1 -cp /usr/local/lib/lab:"$d/out" Ask "$2" "$3") > "$d/page" 2> "$d/log"; }
# normal use first
mkdir "$d/works" "$d/broken"; printf 'boat;seven\n<b>;nothing\n' | tee "$d/works/orders.csv" "$d/works/stock.csv" > "$d/works/returns.csv"
mkdir "$d/works/data"; mv "$d"/works/*.csv "$d/works/data/"
while read -r class page; do
  ask "$d/works" "$class" "$page=boat"; grep -q '^200 ' "$d/page" && grep -q '<p>seven</p>' "$d/page" || { echo "The page of $class.java does not work as before."; exit 1; }
  ask "$d/works" "$class" "$page=whale"; grep -q '^404 ' "$d/page" || { echo "$class.java does not answer 404 any more when somebody asks for something that is not there."; exit 1; }
  # and now without the files of the shop: every page fails
  ask "$d/broken" "$class" "$page=boat"
  grep -qE 'Exception|data/|\.csv|java\.|at App' "$d/page" && { echo "I took the files of the shop away, and $class.java still shows the visitor the text of the exception."; exit 1; }
  grep -q '^5' "$d/page" || { echo "I took the files of the shop away. $class.java has failed, and its status does not say so: it has to be 500."; exit 1; }
  grep -q 'NoSuchFileException\|\.csv' "$d/log" || { echo "The visitor of $class.java does not see the detail now. But it is not in the log either, so the team cannot repair anything."; exit 1; }
done <<'T'
Orders /order?number
Stock /stock?product
Returns /returns?product
T
echo "Every page works, the visitor sees nothing of the inside, and the detail is in the log."
