import os, random, sys, zipfile
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom()
def save(name, text): os.makedirs(os.path.dirname(name) or ".", exist_ok=True); open(name, "w").write(text.strip("\n") + "\n")
SRC, RES = "app/sources/com/bluefin/lanternhome/", "app/resources/"
java = lambda name, body, folder=SRC: save(folder + name + ".java", "package com.bluefin.lanternhome;\n\n" + body.strip("\n"))

# ---- The sheet of the app
extra = R.choice(["READ_CONTACTS", "ACCESS_FINE_LOCATION", "RECORD_AUDIO", "READ_CALENDAR"])
perms = ["INTERNET", "CAMERA", "POST_NOTIFICATIONS", extra]; R.shuffle(perms)
inner = {
 "ResetActivity": ("Forgets all the lamps of the house", "new Api(this).forgetAllLamps();"),
 "GuestActivity": ("Lets a guest use the lamps", 'new Api(this).invite(getIntent().getStringExtra("email"));'),
 "HolidayActivity": ("Switches the lamps on and off alone, as if there were somebody at home", 'new Api(this).holidays(getIntent().getBooleanExtra("on", false));') }
door = R.choice(list(inner)); order = list(inner); R.shuffle(order)
one = lambda n, e: f'        <activity android:name="com.bluefin.lanternhome.{n}" android:exported="{e}" />'
save(RES + "AndroidManifest.xml", f'''<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.bluefin.lanternhome" android:versionCode="32" android:versionName="3.2">

    <uses-sdk android:minSdkVersion="26" android:targetSdkVersion="36" />

''' + "\n".join(f'    <uses-permission android:name="android.permission.{p}" />' for p in perms) + '''

    <application
        android:label="@string/app_name"
        android:debuggable="true"
        android:allowBackup="true"
        android:usesCleartextTraffic="true"
        android:networkSecurityConfig="@xml/network_security_config">

        <activity android:name="com.bluefin.lanternhome.MainActivity" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

        <activity android:name="com.bluefin.lanternhome.LampActivity" android:exported="true">
            <intent-filter android:autoVerify="true">
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="https" android:host="lamps.lantern.example" android:pathPrefix="/lamp/" />
            </intent-filter>
        </activity>

''' + "\n".join(one(n, "true" if n == door else "false") for n in order + ["HelpActivity"]) + '''
    </application>
</manifest>''')
save(RES + "res/xml/network_security_config.xml", '''<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <base-config cleartextTrafficPermitted="true">
        <trust-anchors>
            <certificates src="system" />
            <certificates src="user" />
        </trust-anchors>
    </base-config>
    <domain-config cleartextTrafficPermitted="true">
        <domain includeSubdomains="true">test.bluefin.example</domain>
    </domain-config>
</network-security-config>''')
save("what-it-does.txt", '''LANTERN HOME, version 3.2. Made by Bluefin Studio for Lantern Supplies.

- You add a lamp by pointing the camera at the code that is under it.
- You switch your lamps on and off from anywhere. They speak with api.lantern.example.
- It tells you with a notification if a lamp has been on all night.
- The settings let you forget all the lamps, invite a guest, or simulate that you are at home.
  The screen of the settings asks for the password first.
- The help is a page of the website, inside the app.''')

# ---- Three keys, and only one of them is a secret
names = ["client_key", "service_key", "app_key"]; R.shuffle(names); kmap, kcrash, secret = names
val = lambda: "".join(R.choice("abcdefghjkmnpqrstuvwxyz23456789") for _ in range(24))
rows = [("app_name", "Lantern Home"), ("api_url", "https://api.lantern.example"), ("test_url", "http://test.bluefin.example"), ("help_url", "https://www.lantern.example/help"), ("welcome", "Good evening. Your lamps are waiting.")] + [(n, val()) for n in sorted(names)]
save(RES + "res/values/strings.xml", '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n' + "\n".join(f'    <string name="{n}">{v}</string>' for n, v in rows) + "\n</resources>")

java("MainActivity", '''import android.app.Activity;
import android.os.Bundle;

/** The first screen: the list of your lamps. */
public class MainActivity extends Activity {
    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        if (new Session(this).load() == null) { showLogin(); return; }
        showLamps(new Api(this).lamps());
    }

    private void showLogin() { /* a form with a name and a password */ }
    private void showLamps(Object lamps) { /* a list with a switch for each one */ }
}''')
java("LampActivity", '''import android.app.Activity;
import android.os.Bundle;

/** Opens one lamp, from a link such as https://lamps.lantern.example/lamp/1042 */
public class LampActivity extends Activity {
    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        String id = getIntent().getData().getLastPathSegment();
        if (!id.matches("[0-9]+") || new Session(this).load() == null) { finish(); return; }
        showLamp(id);   // it only shows it. The person presses the switch
    }

    private void showLamp(String id) { /* the lamp, and its switch */ }
}''')
for n, (what, line) in inner.items():
    java(n, f'''import android.app.Activity;
import android.os.Bundle;

/** {what}. We come here from the settings, and the settings have asked for the password. */
public class {n} extends Activity {{
    @Override protected void onCreate(Bundle state) {{
        super.onCreate(state);
        {line}
        finish();
    }}
}}''')
uses = [(kmap, f'''    /** The picture of the map. The company of the maps only accepts this key from this app. */
    String map(String city) {{ return get("https://maps.example/" + city + "?key=" + text(R.string.{kmap}), null); }}'''),
 (kcrash, f'''    /** Tells us when the app breaks. With this key you can write a notice, and you cannot read any. */
    void broken(String where) {{ post("https://notices.example/new?key=" + text(R.string.{kcrash}), null, where); }}'''),
 (secret, f'''    /** The guests have no account, so for them we ask as the shop, and not as a customer. */
    String guestLamps(String house) {{ return get(text(R.string.api_url) + "/v1/houses/" + house + "/lamps", text(R.string.{secret})); }}''')]
R.shuffle(uses)
java("Api", '''import android.content.Context;

/** Speaks with the server. */
class Api {
    private final Context context;
    Api(Context context) { this.context = context; }

    String lamps() { return get(text(R.string.api_url) + "/v1/lamps", new Session(context).load()); }
    void on(String lamp) { post(text(R.string.api_url) + "/v1/lamps/" + lamp + "/on", new Session(context).load(), ""); }

''' + "\n\n".join(t for _, t in uses) + '''

    void forgetAllLamps() { post(text(R.string.api_url) + "/v1/forget", new Session(context).load(), ""); }
    void invite(String email) { post(text(R.string.api_url) + "/v1/guests", new Session(context).load(), email); }
    void holidays(boolean on) { post(text(R.string.api_url) + "/v1/holidays", new Session(context).load(), "" + on); }

    private String text(int id) { return context.getString(id); }
    /** Sends the header Authorization: Bearer KEY, if there is a key. */
    private String get(String address, String key) { return Net.send("GET", address, key, null); }
    private void post(String address, String key, String body) { Net.send("POST", address, key, body); }
}''')
java("Session", '''import android.content.Context;
import android.util.Log;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;

/** Keeps the token of the customer. Whoever has this text is the customer, for the server. */
public class Session {
    private final Context context;
    public Session(Context context) { this.context = context; }

    private File file() { return new File(context.getExternalFilesDir(null), "session.txt"); }

    public void save(String token) {
        Log.d("Session", "new token: " + token);
        try { Files.writeString(file().toPath(), token); }
        catch (IOException e) { throw new RuntimeException(e); }
    }

    /** The token, or null if nobody has logged in. */
    public String load() {
        try { return file().exists() ? Files.readString(file().toPath()) : null; }
        catch (IOException e) { return null; }
    }

    public void forget() { file().delete(); }
}''')
tools = {"session": ("String", "return new Session(screen).load();", "the token, for the chat"), "allLampsOn": ("void", "screen.everything(true);", "a joke for the summer party"), "openSettings": ("void", "screen.settings();", "a short way for the tests")}
bridge = R.choice(list(tools)); order = list(tools); R.shuffle(order); parts = []
for n in order:
    t, body, why = tools[n]; parts.append(f"        /** {why[0].upper() + why[1:]} */\n" + ("        @JavascriptInterface\n" if n == bridge else "") + f"        public {t} {n}() {{ {body} }}")
parts.insert(R.randint(0, 3), "        /** The button Close of the page */\n        @JavascriptInterface\n        public void close() { screen.finish(); }")
java("HelpActivity", '''import android.app.Activity;
import android.os.Bundle;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;

/** The help: the page of the website, inside the app. */
public class HelpActivity extends Activity {
    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        WebView page = new WebView(this);
        page.getSettings().setJavaScriptEnabled(true);
        page.addJavascriptInterface(new Bridge(this), "Lantern");
        page.loadUrl(getString(R.string.help_url));
        setContentView(page);
    }

    void everything(boolean on) { /* all the lamps of the house */ }
    void settings() { /* the settings, without the password */ }

    static class Bridge {
        private final HelpActivity screen;
        Bridge(HelpActivity screen) { this.screen = screen; }

''' + "\n\n".join(parts) + '''
    }
}''')

# ---- The package itself: a zip with the names of a real one
with zipfile.ZipFile("lantern-home.apk", "w") as z:
    for n in ["AndroidManifest.xml", "classes.dex", "resources.arsc", "res/layout/main.xml", "res/xml/network_security_config.xml", "res/drawable/lamp.png", "META-INF/MANIFEST.MF"]: z.writestr(n, "An invented package. Its pieces are in the folder app, already taken apart.\n")

# ---- What the server wrote on one evening
t0 = datetime(2027, 7, R.randint(10, 20), 18, 0); L = []; used = set()
def address():
    while True:
        a = f"{R.choice(['203.0.113', '198.51.100'])}.{R.randint(2, 250)}"
        if a not in used: used.add(a); return a
def line(t, who, name, app, verb, path, status): L.append((t, f"{t:%Y-%m-%dT%H:%M:%SZ} {who} {name} {app} {verb} {path} {status}"))
people = ["lola", "iker", "noa", "ruth", "paul", "omar", "elsa", "hugo", "irene", "mario", "hotel-sol", "sofia"]
for n, name in enumerate(people):
    a = address(); app = "LanternHome/2.9" if n in (3, 8) else "LanternHome/3.2"; mine = R.sample(range(1100, 1900), 14 if name == "hotel-sol" else R.randint(1, 3))
    for _ in range(R.randint(1, 3)):
        t = t0 + timedelta(seconds=R.randint(0, 5 * 3600))
        line(t, a, name, app, "GET", "/v1/me", 200); t += timedelta(seconds=1); line(t, a, name, app, "GET", "/v1/lamps", 200)
        for lamp in (mine if name == "hotel-sol" else R.sample(mine, R.randint(1, len(mine)))):
            t += timedelta(seconds=R.randint(2, 9)); line(t, a, name, app, "POST", f"/v1/lamps/{lamp}/{R.choice(['on', 'off'])}", 200)
        if n == 6: t += timedelta(seconds=4); line(t, a, name, app, "POST", "/v1/lamps/1999/on", 403)   # a lamp that is not hers any more
robot = address(); t = t0 + timedelta(hours=2, minutes=R.randint(0, 90)); first = R.randint(1200, 1500)
for k in range(R.randint(24, 33)): t += timedelta(seconds=R.randint(1, 2)); line(t, robot, R.choice(["marta88"]), "LanternHome/3.2", "POST", f"/v1/lamps/{first + k}/on", 403)
for k in range(30): line(t0 + timedelta(minutes=10 * k), "10.13.10.5", "-", "curl/8.5.0", "GET", "/v1/health", 200)
save("requests.log", "\n".join(x for _, x in sorted(L)))

# ---- Version 3.3 and the report of an automatic tool. It says the same of a good class and of a bad one
N = "next/sources/com/bluefin/lanternhome/"
two = {
"Pairing": ("warning", "The App uses an insecure Random Number Generator.", '''import java.util.List;
import java.util.Random;

class Pairing {
    /** A colour for a new lamp, so that the list is not sad. */
    String colour() { return List.of("red", "gold", "green", "blue").get(new Random().nextInt(4)); }
}''', '''import java.util.Random;

class Pairing {
    /** The code that a guest writes to use the lamps of this house. */
    String code() { return String.format("%06d", new Random().nextInt(1_000_000)); }
}'''),
"Pictures": ("warning", "MD5 is a weak hash known to have hash collisions.", '''import java.security.MessageDigest;

class Pictures {
    /** A short name for the file of a photo that we have downloaded already. */
    String nameFor(String address) throws Exception { return hex(MessageDigest.getInstance("MD5").digest(address.getBytes())) + ".png"; }
}''', '''import java.security.MessageDigest;

class Pictures {
    /** The photos of the house have a password. We keep its hash, and we compare. */
    boolean open(String password, String kept) throws Exception { return hex(MessageDigest.getInstance("MD5").digest(password.getBytes())).equals(kept); }
}'''),
"History": ("warning", "App uses SQLite Database and execute raw SQL query. Untrusted user input in raw SQL queries can cause SQL Injection.", '''import android.database.sqlite.SQLiteDatabase;

class History {
    /** Once a month we delete what is old. */
    void clean(SQLiteDatabase db) { db.execSQL("DELETE FROM history WHERE day < date('now', '-90 days')"); }
}''', '''import android.database.sqlite.SQLiteDatabase;

class History {
    /** The name of the lamp is written by any guest of the house. */
    void add(SQLiteDatabase db, String lamp) { db.execSQL("INSERT INTO history (lamp) VALUES ('" + lamp + "')"); }
}'''),
"Net": ("info", "The App logs information. Sensitive information should never be logged.", '''import android.util.Log;

class Net {
    static String send(String verb, String address, String key, String body) {
        String answer = Http.call(verb, address, key, body);
        Log.i("Net", verb + " " + answer.length() + " letters");
        return answer;
    }
}''', '''import android.util.Log;

class Net {
    static String send(String verb, String address, String key, String body) {
        Log.i("Net", verb + " " + address + " Bearer " + key);
        return Http.call(verb, address, key, body);
    }
}'''),
"Texts": ("warning", "Files may contain hardcoded sensitive information like usernames, passwords, keys etc.", '''class Texts {
    /** The names of the boxes of the form. */
    static final String BOX_USER = "username", BOX_PASSWORD = "password";
    static final String FORGOTTEN_PASSWORD = "Have you forgotten it?";
}''', f'''class Texts {{
    /** The account with which the app sends the messages of the support team. */
    static final String MAIL_USER = "support@bluefin.example";
    static final String MAIL_PASSWORD = "{R.choice(['Lamp', 'Tide', 'Mast'])}-{val()[:8]}";
}}'''),
"Export": ("warning", "App can read/write to External Storage. Any App can read data written to External Storage.", '''import android.content.Context;
import java.io.File;
import java.nio.file.Files;

class Export {
    /** The button "Save the drawing of my house as a photo", for the person to print it. */
    void drawing(Context c, byte[] photo) throws Exception { Files.write(new File(c.getExternalFilesDir("Pictures"), "house.png").toPath(), photo); }
}''', '''import android.content.Context;
import java.io.File;
import java.nio.file.Files;

class Export {
    /** The Wi-Fi of the house, so that the next lamp does not have to ask for it. */
    void wifi(Context c, String name, String password) throws Exception { Files.writeString(new File(c.getExternalFilesDir(null), "wifi.txt").toPath(), name + ";" + password); }
}''') }
real = R.sample(list(two), 3); F = []
for n, (level, title, good, bad) in two.items(): java(n, bad if n in real else good, N); F.append((level, title, n + ".java", n in real))
java("Version", 'class Version {\n    /** Four numbers: big, small, repair and build. */\n    static final String NUMBER = "3.3.0.12";\n}', N)
java("Share", '''import android.content.ClipData;
import android.content.ClipboardManager;

class Share {
    /** The button "Copy the number of this lamp", for when somebody calls the shop. */
    void copy(ClipboardManager clipboard, String lamp) { clipboard.setPrimaryClip(ClipData.newPlainText("lamp", lamp)); }
}''', N)
java("Manual", '''import android.app.DownloadManager;
import android.net.Uri;

class Manual {
    /** The instructions in PDF. */
    void download(DownloadManager manager) { manager.enqueue(new DownloadManager.Request(Uri.parse("https://www.lantern.example/manual.pdf"))); }
}''', N)
java("Camera", '''import java.io.File;
import java.nio.file.Files;

class Camera {
    /** The photo of the code that is under the lamp. We read the number, and we delete it. */
    String read(byte[] photo) throws Exception {
        File file = File.createTempFile("code", ".png");
        try { Files.write(file.toPath(), photo); return Codes.numberIn(file); } finally { file.delete(); }
    }
}''', N)
java("Sizes", '''import android.content.Context;

class Sizes {
    /** How big the person wants the letters. */
    void keep(Context c, int size) { c.getSharedPreferences("sizes", Context.MODE_PRIVATE).edit().putInt("letters", size).apply(); }
}''', N)
java("Home", '''import java.io.File;

class Home {
    /** A telephone that its owner has opened completely. We only show a notice. */
    boolean rooted() { return new File("/system/bin/su").exists(); }
}''', N)
F += [("info", "App has a Network Security Configuration [android:networkSecurityConfig=@xml/network_security_config]", "AndroidManifest.xml", False),
 ("warning", "Activity (com.bluefin.lanternhome.LampActivity) is not Protected. [android:exported=true]", "AndroidManifest.xml", False),
 ("warning", "App can be installed on a vulnerable Android version 8.0, [minSdk=26]", "AndroidManifest.xml", False),
 ("info", "App can write to App Directory. Sensitive Information should be encrypted.", "Sizes.java", False),
 ("good", "This App may have root detection capabilities.", "Home.java", False),
 ("warning", "IP Address disclosure", "Version.java", False),
 ("info", "This App copies data to clipboard. Sensitive data should not be copied to clipboard as other applications can access it.", "Share.java", False),
 ("info", "This App download files using Android Download Manager", "Manual.java", False),
 ("warning", "App creates temp file. Sensitive information should never be written into a temp file.", "Camera.java", False)]
R.shuffle(F); assert len(F) == 15
save("next/report.txt", "LANTERN HOME 3.3 - what the automatic tool has found\n\n" + "\n".join(f"{i:2}  {l:8} {f:20} {t}" for i, (l, t, f, _) in enumerate(F, 1)))
print(f"extra={extra}\ndoor={door}\nkey={secret}\nbridge={bridge}\nrobot={robot}\nreport={' '.join(str(i) for i, x in enumerate(F, 1) if x[3])}")
