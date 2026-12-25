import java.io.*;
import java.net.Socket;

/** The website of the foundry. It asks the memory, in this same machine, how many pieces have been ordered today. */
public class App {
    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.get("/", request -> Web.page("The glass foundry", "<p>Pieces ordered today: " + Web.escape(memory("GET orders")) + "</p>"));
        web.start(80);
    }

    static String memory(String order) {
        try (Socket socket = new Socket("127.0.0.1", 6379)) {
            socket.setSoTimeout(2000);
            socket.getOutputStream().write((order + "\r\n").getBytes());
            BufferedReader answer = new BufferedReader(new InputStreamReader(socket.getInputStream()));
            return answer.readLine().startsWith("$") ? answer.readLine() : "nobody knows";
        } catch (Exception e) { return "nobody knows"; }
    }
}
