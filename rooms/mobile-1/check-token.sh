# Session.java is built with small stand-ins of the classes of Android. Then the token is saved, and somebody looks for it
S=/home/student/phone/app/sources/com/bluefin/lanternhome/Session.java
[ -f "$S" ] || { echo "Session.java is missing. Press Reset."; exit 1; }
D=$(mktemp -d) || exit 1; trap 'rm -rf "$D"' EXIT; mkdir -p "$D"/src "$D"/out "$D"/phone
put() { cat > "$D/src/$1.java"; }
put Context <<'J'
package android.content;
import java.io.*;
import java.nio.file.*;
public class Context {
    public static final int MODE_PRIVATE = 0, MODE_WORLD_READABLE = 1, MODE_WORLD_WRITEABLE = 2, MODE_APPEND = 32768;
    static final File home = new File(System.getProperty("phone"));
    static File in(String name) { File f = new File(home, name); f.mkdirs(); return f; }
    static void only(int mode) { if (mode != 0 && mode != 32768) throw new SecurityException("that mode is not allowed since Android 7"); }
    public Context getApplicationContext() { return this; }
    public String getPackageName() { return "com.bluefin.lanternhome"; }
    public File getFilesDir() { return in("inside/files"); }
    public File getNoBackupFilesDir() { return in("inside/no_backup"); }
    public File getCacheDir() { return in("cache"); }
    public File getDataDir() { return in("inside"); }
    public File getDir(String name, int mode) { only(mode); return in("inside/app_" + name); }
    public File getFileStreamPath(String name) { return new File(getFilesDir(), name); }
    public File getExternalFilesDir(String type) { return in("outside/files" + (type == null ? "" : "/" + type)); }
    public File[] getExternalFilesDirs(String type) { return new File[] { getExternalFilesDir(type) }; }
    public File getExternalCacheDir() { return in("outside/cache"); }
    public FileOutputStream openFileOutput(String name, int mode) throws FileNotFoundException { only(mode); return new FileOutputStream(getFileStreamPath(name), mode == 32768); }
    public FileInputStream openFileInput(String name) throws FileNotFoundException { return new FileInputStream(getFileStreamPath(name)); }
    public boolean deleteFile(String name) { return getFileStreamPath(name).delete(); }
    public boolean deleteSharedPreferences(String name) { return new File(in("inside/shared_prefs"), name).delete(); }
    public SharedPreferences getSharedPreferences(String name, int mode) { only(mode); return new Kept(new File(in("inside/shared_prefs"), name)); }
    static class Kept implements SharedPreferences {
        final File file; final java.util.Properties all = new java.util.Properties();
        Kept(File file) { this.file = file; if (file.exists()) try (var in = new FileInputStream(file)) { all.load(in); } catch (IOException e) { throw new UncheckedIOException(e); } }
        public String getString(String k, String other) { return all.getProperty(k, other); }
        public boolean contains(String k) { return all.containsKey(k); }
        public Editor edit() { return new Editor() {
            public Editor putString(String k, String v) { if (v == null) all.remove(k); else all.setProperty(k, v); return this; }
            public Editor remove(String k) { all.remove(k); return this; }
            public Editor clear() { all.clear(); return this; }
            public void apply() { commit(); }
            public boolean commit() { try (var out = new FileOutputStream(file)) { all.store(out, null); return true; } catch (IOException e) { return false; } } }; }
    }
}
J
put SharedPreferences <<'J'
package android.content;
public interface SharedPreferences {
    String getString(String key, String other); boolean contains(String key); Editor edit();
    interface Editor { Editor putString(String key, String value); Editor remove(String key); Editor clear(); void apply(); boolean commit(); }
}
J
put Log <<'J'
package android.util;
public class Log {
    static int write(String a, String b) { try (var w = new java.io.FileWriter(System.getProperty("phone") + "/log.txt", true)) { w.write(a + " " + b + "\n"); } catch (java.io.IOException e) { } return 0; }
    public static int v(String t, String m) { return write(t, m); } public static int d(String t, String m) { return write(t, m); } public static int i(String t, String m) { return write(t, m); }
    public static int w(String t, String m) { return write(t, m); } public static int e(String t, String m) { return write(t, m); }
    public static int w(String t, String m, Throwable x) { return write(t, m + x); } public static int e(String t, String m, Throwable x) { return write(t, m + x); }
}
J
put Base64 <<'J'
package android.util;
public class Base64 { public static final int DEFAULT = 0, NO_WRAP = 2;
    public static String encodeToString(byte[] b, int f) { return java.util.Base64.getEncoder().encodeToString(b); } public static byte[] decode(String s, int f) { return java.util.Base64.getDecoder().decode(s); } }
J
put Environment <<'J'
package android.os;
public class Environment { public static final String DIRECTORY_DOWNLOADS = "Download", DIRECTORY_DOCUMENTS = "Documents";
    public static java.io.File getExternalStorageDirectory() { var f = new java.io.File(System.getProperty("phone"), "outside"); f.mkdirs(); return f; }
    public static java.io.File getExternalStoragePublicDirectory(String n) { var f = new java.io.File(getExternalStorageDirectory(), n); f.mkdirs(); return f; } }
J
put Try <<'J'
import com.bluefin.lanternhome.Session;
public class Try { public static void main(String[] a) {
    try { Session s = new Session(new android.content.Context()); if (a[0].equals("save")) s.save(a[1]); else if (a[0].equals("load")) System.out.print(s.load()); else s.forget(); }
    catch (Throwable e) { System.out.print("STOP " + e); } } }
J
javac -nowarn -d "$D/out" "$S" "$D"/src/*.java 2> "$D/err" || { echo "It does not compile, with the classes that this lab has (Context, SharedPreferences, Log, Base64, Environment): $(grep error "$D/err" | head -2 | sed 's|.*/||' | tr '\n' ' ')"; exit 1; }
app() { java -XX:TieredStopAtLevel=1 -Dphone="$D/phone" -cp "$D/out" Try "$@"; }
T=tok-$RANDOM$RANDOM-lola; B=$(printf %s "$T" | base64)
r=$(app load); [ "$r" = null ] || { echo "Before anybody logs in, load has to give null. It gives: $r"; exit 1; }
r=$(app save "$T"); [ -z "$r" ] || { echo "save stops: ${r#STOP }"; exit 1; }
if [ -f "$D/phone/log.txt" ] && grep -qF -e "$T" -e "$B" -e "${T:0:9}" "$D/phone/log.txt"; then echo "The token is still written in the log of the telephone."; exit 1; fi
if [ -d "$D/phone/outside" ] && [ -n "$(find "$D/phone/outside" -type f)" ]; then echo "There is still a file in the external storage, and that place is not only for this app."; exit 1; fi
if [ -d "$D/phone/cache" ] && [ -n "$(find "$D/phone/cache" -type f)" ]; then echo "The cache is private, but the telephone empties it when it needs room, and the customer would be out. Choose a place that stays."; exit 1; fi
r=$(app load); [ "$r" = "$T" ] || { echo "The app closes, opens again, and the token is not there: the customer has to log in every time. Did you save it, with apply()? load gives: $r"; exit 1; }
r=$(app save "$T-2"); r=$(app load); [ "$r" = "$T-2" ] || { echo "With a new token, load still gives something else: $r"; exit 1; }
r=$(app forget); r=$(app load); [ "$r" = null ] || { echo "After forget, load has to give null. It gives: $r"; exit 1; }
if grep -rqF -e "$T" "$D/phone"; then echo "After forget, the token is still somewhere in the telephone."; exit 1; fi
echo "The token is in the private place of the app, and nobody else hears it."
