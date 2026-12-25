/** Plays the website of somebody else. You open it with another name, localhost, so for the browser it is another origin. */
public class Stranger {
    private static final String PAGE = """
        <!doctype html>
        <html lang="en">
        <meta charset="utf-8">
        <title>Free lamps</title>
        <style>
          body { font: 17px/1.6 system-ui; max-width: 42rem; margin: 3rem auto; padding: 0 1rem; background: #fff6dc }
          button { font: inherit; padding: .35rem .6rem }
          .box { position: relative; width: 300px; height: 62px; overflow: hidden }
          .box button { width: 300px; height: 62px }
          .box iframe { position: absolute; left: -8px; top: -160px; width: 600px; height: 420px; border: 0; opacity: 0 }
          #glass:checked ~ .box { overflow: visible; margin: 170px 0 220px }
          #glass:checked ~ .box iframe { opacity: .7 }
        </style>
        <h1>Free lamps</h1>
        <p>I am another website. My origin is <b id="me"></b>.</p>
        <p><button id="read">1. Read the data of my visitor</button></p>
        <pre id="out"></pre>
        <p>2. You have won a lamp!</p>
        <input type="checkbox" id="glass"> <label for="glass">show the glass</label>
        <div class="box"><button>I want my lamp</button><iframe src="http://127.0.0.1:8088/"></iframe></div>
        <script>
          const write = (id, text) => { document.getElementById(id).textContent = text; };
          write("me", location.origin);
          document.getElementById("read").onclick = () =>
            fetch("http://127.0.0.1:8088/me", { credentials: "include" })
              .then((answer) => answer.text())
              .then((text) => write("out", "I have read it: " + text))
              .catch(() => write("out", "The browser does not let me read the answer."));
        </script>
        </html>
        """;

    public static Web.Reply page(Web.Request request) { return new Web.Reply(200, PAGE); }
}
