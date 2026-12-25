import java.io.ByteArrayInputStream;
import javax.xml.parsers.*;
import javax.xml.stream.*;
import org.w3c.dom.*;

/** The page for the suppliers: they send their offers and their logos, as files. */
public class App {

    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.get("/", App::home);
        web.post("/offer", App::offer);
        web.post("/logo", App::logo);
        web.start(80);
    }

    static Web.Reply home(Web.Request request) {
        return Web.page("Lantern Supplies: for our suppliers", """
            <form method="post" action="/offer" enctype="multipart/form-data">
              <p><label>Your offer, in XML <input type="file" name="offer"></label> <button>Send</button></p>
            </form>
            <form method="post" action="/logo" enctype="multipart/form-data">
              <p><label>Your logo, in SVG <input type="file" name="logo"></label> <button>Send</button></p>
            </form>""");
    }

    static Web.Reply offer(Web.Request request) {
        Web.Upload file = request.files.get("offer");
        if (file == null) return Web.page(400, "We need a file", "");
        try {
            Element offer = readOffer(file.data()).getDocumentElement();
            return Web.page("We have received your offer", "<p>From: %s</p>\n<p>What: %s</p>\n<p>Conditions: %s</p>"
                .formatted(text(offer, "from"), text(offer, "what"), text(offer, "conditions")));
        } catch (Exception e) {
            System.err.println("offer: " + e.getMessage());
            return Web.page(400, "We cannot read that offer", "<p>Is it an XML file, without DOCTYPE?</p>");
        }
    }

    /** From the bytes of the file to a tree of elements. */
    static Document readOffer(byte[] data) throws Exception {
        DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
        return factory.newDocumentBuilder().parse(new ByteArrayInputStream(data));
    }

    static String text(Element offer, String name) {
        NodeList found = offer.getElementsByTagName(name);
        return found.getLength() == 0 ? "-" : Web.escape(found.item(0).getTextContent().strip());
    }

    static Web.Reply logo(Web.Request request) {
        Web.Upload file = request.files.get("logo");
        if (file == null) return Web.page(400, "We need a file", "");
        try {
            return Web.page("We have received your logo", "<p>Its title is: " + Web.escape(readTitle(file.data())) + "</p>");
        } catch (Exception e) {
            System.err.println("logo: " + e.getMessage());
            return Web.page(400, "We cannot read that logo", "<p>Is it an SVG file?</p>");
        }
    }

    /** A logo can be very big, so this reads it piece by piece, and stops after the title. */
    static String readTitle(byte[] data) throws Exception {
        XMLInputFactory factory = XMLInputFactory.newInstance();
        XMLStreamReader reader = factory.createXMLStreamReader(new ByteArrayInputStream(data));
        while (reader.hasNext())
            if (reader.next() == XMLStreamConstants.START_ELEMENT && reader.getLocalName().equals("title")) return reader.getElementText();
        return "it does not have one";
    }
}
