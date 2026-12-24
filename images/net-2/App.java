/** The staff page of the station. It has no encryption, and that is the point of the room. */
public class App {
    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.get("/", q -> Web.page("Lantern staff", "<p>Staff only.</p>"));
        web.post("/login", q -> Web.page("Welcome", "<p>Good evening, " + Web.escape(q.form.getOrDefault("user", "")) + ".</p>"));
        web.start(80);
    }
}
