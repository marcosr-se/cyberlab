cd /home/student/phone/app/resources
grep -vE 'READ_CONTACTS|ACCESS_FINE_LOCATION|RECORD_AUDIO|READ_CALENDAR|android:debuggable|android:usesCleartextTraffic' AndroidManifest.xml \
  | sed -e 's/allowBackup="true"/allowBackup="false"/' -e '/ResetActivity/s/"true"/"false"/' -e '/GuestActivity/s/"true"/"false"/' -e '/HolidayActivity/s/"true"/"false"/' > ../new.xml
cat ../new.xml > AndroidManifest.xml; rm ../new.xml
cat > res/xml/network_security_config.xml <<'X'
<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <base-config cleartextTrafficPermitted="false">
        <trust-anchors>
            <certificates src="system" />
        </trust-anchors>
    </base-config>
</network-security-config>
X
cat > ../sources/com/bluefin/lanternhome/Session.java <<'J'
package com.bluefin.lanternhome;

import android.content.Context;
import android.content.SharedPreferences;

/** Keeps the token of the customer. Whoever has this text is the customer, for the server. */
public class Session {
    private final SharedPreferences kept;
    public Session(Context context) { kept = context.getSharedPreferences("session", Context.MODE_PRIVATE); }

    public void save(String token) { kept.edit().putString("token", token).apply(); }

    /** The token, or null if nobody has logged in. */
    public String load() { return kept.getString("token", null); }

    public void forget() { kept.edit().remove("token").apply(); }
}
J
