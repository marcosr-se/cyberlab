## Written by somebody else

Lantern has an app now. You point the telephone at a lamp, and from then on you switch it on from the bus. Vera is delighted. She wants to publish it on Thursday.

The app was written by another company, Bluefin Studio. Nobody at Lantern has looked inside. Ada puts the package on your table: *you know Java, and this is Java*.

Press **Start machine**. An app for Android arrives in a file that ends in `.apk`. It has a secret: it is a **zip**. `jar`, which came with your Java, opens it. With `tf` it only shows the list:

```run
cd ~/phone
jar tf lantern-home.apk
```

| Piece | What it is |
|---|---|
| `AndroidManifest.xml` | the identity card: what it is called, what it asks for, which doors it has |
| `classes.dex` | the program: Java or Kotlin, compiled for Android |
| `res/` and `resources.arsc` | texts, pictures and settings |
| `META-INF/`, and a block inside the file | the signature of who made it |

Those pieces are compiled, but that is not a lock. There are free tools that go backwards: [jadx](https://github.com/skylot/jadx) gives you the Java, and [apktool](https://apktool.org) gives you the XML. It takes them a minute.

> **Whoever has the app has its program.** Every customer has a copy, and so does everybody who downloads it. It is as the JavaScript of a page: you give it away.

The case is invented, and you have it already taken apart, in the same folders that jadx makes. There is no telephone here, and you do not need one:

```run
find app -type f
cat what-it-does.txt
```

## The identity card

Begin with the manifest. Always:

```run
less app/resources/AndroidManifest.xml
```

(The arrows move, and `q` leaves.) Look at the lines `uses-permission`. Each app lives in a box of its own, and it cannot touch anything outside. These are the holes that it asks for in the box:

| Kind | Examples | Who says yes |
|---|---|---|
| normal | `INTERNET` | the telephone, without asking |
| dangerous | the camera, the place, the microphone, the contacts, the calendar | the **person**, when the app needs it for the first time |

The person can say *only this time*, and can take it back in the settings. So a good app asks at the right moment: the camera when you press *add a lamp*, and not when you open the app. And it goes on working if they say no.

The question for each one is the one of **Trust No Input** and its `GRANT`: *what would stop working without it?* If the answer is *nothing*, take it out. What the app cannot read, nobody can steal through the app. And you do not have to explain it to the customers either: the shops of apps make you say which data you collect.

[[extra]]

## Doors between apps

Now the `activity` lines. Each screen of the app is an **Activity**, and in Android an app can open the screen of another one. It sends it a message, called an **Intent**. That is how the map opens when you press an address.

| | Who can open that screen |
|---|---|
| `android:exported="false"` | only the app itself |
| `android:exported="true"` | **any app of the telephone**, also the torch that somebody downloaded yesterday |

Some have to be open. `MainActivity` is the icon: the telephone has to open it. `LampActivity` has an `intent-filter` for links: when somebody presses `https://lamps.lantern.example/lamp/1042`, the app opens there. It is called a **deep link**.

An open door is not a mistake. It is a door where a **stranger speaks**, as in **Reading Code for Trouble**. So look at what is behind it:

```run
cat app/sources/com/bluefin/lanternhome/LampActivity.java
```

It looks at the number, it looks at whether there is somebody logged in, and it only **shows** the lamp. That one is right.

> In the link, `autoVerify="true"` makes the telephone ask your website: *is this your app?* The answer is a file, `assetlinks.json`. Without that, another app can say that your links are for it. With addresses of your own, such as `lantern://`, nobody checks anything.

There is one more open door in the manifest, without any filter. Nobody outside needs it.

[[door]]

## Who it speaks with

Two words of the workshop have stayed in the manifest, in the line `application`:

| In the manifest | What it does |
|---|---|
| `android:debuggable="true"` | with a cable, a programmer looks inside the app while it runs, and enters its private folder. For the workshop, and never for the street |
| `android:allowBackup="true"` | the data of the app goes into the copies of the telephone. **If you do not write it, it is also true** |

The other thing is the network. You know TLS from **Hashes, Keys and Certificates**: the certificate says whose key this is, and somebody in the middle only sees noise. Android does it alone since version 9, for the apps that are made for it. Unless you tell it not to:

```run
cat app/resources/res/xml/network_security_config.xml
```

| Line | It says |
|---|---|
| `base-config` | for every server that is not mentioned below |
| `cleartextTrafficPermitted="true"` | it may speak with `http`, without encryption |
| `certificates src="system"` | trust the authorities of the telephone. This is what you want |
| `certificates src="user"` | trust also the ones that **somebody has added** to this telephone |
| `domain-config` | other rules for one server. Here, the one of the tests of Bluefin |

The one of `user` is how Burp is put in the middle to test an app. It is useful in the workshop, and it has its own place, `<debug-overrides>`, which only counts in the versions for tests.

In the manifest there is an old word for the same thing, `usesCleartextTraffic`. When there is a network configuration, the file decides, and Android has announced that it will stop looking at the word. Clean the two, so that they do not say opposite things.

You repair it in this folder, with `nano`. In real life you would ask Bluefin for it: from the pieces nobody makes the app again, except to look.

[[manifest]]

You will hear about one more thing, **pinning**: the app only accepts *this* key, written inside, and not the one of any authority.

| It gives | It costs |
|---|---|
| even if an authority is deceived, nobody gets in the middle | the day that the key of the server changes, **the app of everybody stops working** until they update it |

If you do it, always write a second key, kept in a drawer. For lamps, good TLS is enough. For a bank, it is discussed.

## A secret that everybody has

The app speaks with three companies, and each one has given it a key. In the program they are called `R.string.something`, and that is a name of this file:

```run
cat app/resources/res/values/strings.xml
cat app/sources/com/bluefin/lanternhome/Api.java
```

The three look the same. They are not. You know the question from **What You Leave Behind**: *what can somebody do with it?*

| A key that | Is it a problem? |
|---|---|
| says which app you are, and its owner limits it to this app or to one small thing | no. It is the number of a shop window |
| opens the server as the shop, for the data of everybody | **yes, and there is no way to hide it** |

People try: cutting it in two, writing it in Base64, encrypting it with a key that is… in the app. All that costs whoever looks a coffee, and no more. If the app can read it, so can whoever has the app.

So where does the secret go? **To the server.** The app asks the server with the session of the person, the server decides, and it uses its own key at home.

And a key that has been in a package is a key that has been published. Taking it out of the next version does not help. It is **changed**.

[[key]]

## Where does it keep things?

Lola logs in once, and the app remembers her for months. For that it keeps a text, the **token**. You know it from **Tokens and Trust**: whoever has it is Lola.

An app has many drawers, and they are not the same. In the code you will see `context`: it is the object with which Android gives an app its own things, its folders and its texts. `Session` already has one.

| The drawer | Who can open it | What for |
|---|---|---|
| `context.getSharedPreferences("name", Context.MODE_PRIVATE)` | only this app | small things with a name: settings, a token |
| `context.getFilesDir()` | only this app | its files |
| its SQLite database | only this app | lists and tables |
| `context.getCacheDir()` | only this app, but the telephone **empties it** when it needs room | what you can download again |
| `context.getExternalFilesDir(null)` | a computer with a cable. In old versions of Android, also other apps | what the person wants to take away, such as a photo |
| `Log.d("…", text)` | whoever connects a cable. And it often ends in the reports of errors | that something has happened, and never a secret |
| the **Android Keystore** | nobody. It makes a key, and it uses it inside, without giving it to the app | the key that signs or encrypts, sometimes only after your finger |

*Only this app* has one exception: a telephone that its owner has opened completely (*rooted*). There the walls are for decoration.

`SharedPreferences` is a `Map` that is kept on the disk. To write, you open it, and you close it with `apply()`:

```java
SharedPreferences kept = context.getSharedPreferences("settings", Context.MODE_PRIVATE);
kept.edit().putString("colour", "gold").apply();     // edit().remove("colour").apply() takes it out
String colour = kept.getString("colour", null);      // null if it is not there
```

> In many tutorials you will read `EncryptedSharedPreferences`. Google has retired it. For a token, the private drawer, without copies and with a token that expires, is a normal answer.

Look at where Bluefin keeps it:

```run
cat app/sources/com/bluefin/lanternhome/Session.java
```

[[token]]

## A page inside the app

The help is a page of the website. The app shows it in a **WebView**, which is a browser without its bar. And somebody wanted the page to have a button to close the screen. So the page needs to call the Java:

```run
less app/sources/com/bluefin/lanternhome/HelpActivity.java
```

```
 the page (JavaScript)   Lantern.close()  ───►  the method close() of the app
                              ▲
              addJavascriptInterface(new Bridge(this), "Lantern")
```

It is a bridge between two worlds, and it does not ask who is crossing. **Any** program of that page can use it: the one of Bluefin, the one of the chat, or the one that somebody has put in a comment, if there is an XSS as in **Someone Else's Script**.

Only the methods with `@JavascriptInterface` just above can be called. So the list is short, and you know how to read it.

[[bridge]]

The rule: a page that is only read does not need a bridge. If there has to be one, it has only what a stranger could press, and that WebView only opens **your** pages.

## Who signs it?

Every app is signed, with the private key of who makes it. It is the signature of **Hashes, Keys and Certificates**. The telephone does not ask an authority who that person is. It asks something else: when an update arrives, *is it the same key as last time?*

| What happens to the key | Result |
|---|---|
| it is safe | only you can update your app |
| somebody steals a copy | they can make a version that the telephones accept as yours |
| it is lost, and there is no other one | nobody can update the app. Not even you |

That is why Google Play offers to keep it (*Play App Signing*): you sign what you send with another key, and if you lose that one, they give you a new one. When an app is also given as a file, without the shop, nobody keeps the key for you.

So ask Bluefin three things: where is the key, who can use it, and **whose is it** if we work with another company one day?

[[sign]]

## The real lock is not in the telephone

All that you have repaired protects Lola, on her telephone. It does not protect Lantern from somebody who has the app and wants to play.

They can read it, change it, and speak with the server without it. The app sends its name in each request, `LanternHome/3.2`, but it is a header. You changed it with `curl -A` in **Between Browser and Server**.

So you already know the most important rule of this room. *May this person switch on this lamp?* is asked **in the server**, every time, as in **Not Your Invoice** and in **APIs Without a Face**. If a button is hidden in the app, it is a decoration.

This is what the server wrote on one evening:

```run
head -12 requests.log
```

```
2027-07-12T19:00:57Z 203.0.113.240 lola LanternHome/3.2 POST /v1/lamps/1271/on 200
└────────1─────────┘ └─────2─────┘ └─3┘ └──────4──────┘ └5─┘ └───────6───────┘ └7┘
        when            address     who  what it says     verb      path      status
                                         that it is
```

When a person opens the app, it always does the same: `GET /v1/me`, `GET /v1/lamps`, and only then can they press a lamp. (The address `10.13.10.5` is Ada, who asks if the server is alive.)

A `403` alone is not an attack: somebody has given a lamp to their sister, and still tries it. A hotel has many lamps, and they are all its own. Look for a **behaviour** that the app does not have.

[[robot]]

It got nothing: look at the last column. If the check had been in the app, tonight there would be thirty houses with all the lights on.

## A list so that you forget nothing

You have looked at the app without a list, and you have found a lot. Next time you will use the one that everybody uses, the **MASVS** of OWASP: what a safe app has to have, in eight groups.

| Group | In this room |
|---|---|
| `MASVS-STORAGE` | the token, the external storage, the log |
| `MASVS-CRYPTO` | good algorithms, and keys that are well kept |
| `MASVS-AUTH` | the session, and the check in the server |
| `MASVS-NETWORK` | TLS, the network configuration, pinning |
| `MASVS-PLATFORM` | open doors, links, the WebView |
| `MASVS-CODE` | updated libraries, and what comes from a stranger |
| `MASVS-RESILIENCE` | making it harder to read and to change. It costs time to whoever looks. **It is an extra, and never the lock** |
| `MASVS-PRIVACY` | asking for little, and saying what for |

The MASVS says **what**. The **MASTG**, its big guide, says **how** each thing is tested. The two are free, in [mas.owasp.org](https://mas.owasp.org/).

And the iPhone? Almost everything has a twin:

| | Android | iPhone (iOS) |
|---|---|---|
| each app in its box | yes | yes |
| the identity card | `AndroidManifest.xml` | `Info.plist` |
| where a secret is kept | Android Keystore, private drawers | **Keychain** |
| only encrypted traffic | network configuration | **App Transport Security**, turned on by default |
| reading the program | easy: it goes back to Java | harder: it is machine code, and the ones of the shop are encrypted. **Harder is not impossible** |

## Fifteen lines, and three problems

Bluefin has worked well: here is version 3.3, with all your repairs. And Tom has put it through an automatic tool. The best known one is [MobSF](https://github.com/MobSF/Mobile-Security-Framework-MobSF). This report is invented, and its sentences are the ones of MobSF:

```run
less next/report.txt
ls next/sources/com/bluefin/lanternhome
```

Tom is frightened: *fifteen!* But the tool only looks for **words** in the program. It sees `MD5` and it shouts, and it does not know what for. The level, `info` or `warning`, is the one of the word, and not the one of your case. You have to open the file, and ask three things:

1. What is it used **for** here? The same function can choose a colour or make a password.
2. Whose is the text that goes in? The one of the programmer, or the one of a stranger?
3. If somebody uses it badly, **what do they get**?

| Noise that you will always see | Why |
|---|---|
| a list of good things, `good` or *has a configuration* | it is not a problem |
| a door that has to be open | you have looked at what is behind it |
| *an old version of Android* | it is a decision, with a number of customers behind it. It goes in a conversation, and not in the list of flaws |

The manifest of 3.3 is the one that you have repaired. For the rest, open each class. They are short.

[[report]]

Fifteen lines, and three that matter. If you send the fifteen to Bluefin, they will repair the easy ones, and they will stop reading you.

## The letter

It is Wednesday. Bluefin asks *what do we have to do to publish tomorrow?* Vera is in copy, so the first two lines are for her.

Order it: what stops the publication, what can wait for the next version, and what you want to know from them. For each thing, what could happen, and not only the name of the setting.

[[letter]]

## If you want more

OWASP has some small apps made to be opened, the [MAS Crackmes](https://mas.owasp.org/crackmes/). In each one there is a text hidden, and you have to find it by reading. The first one for Android can be done with jadx and with what you know of Java. It is optional, and you need to install jadx in your computer.

## What you can do now

You can open an app that you have not written, and in one afternoon say if it can go out:

1. **The identity card**: what it asks for, which doors are open, what has been left from the workshop.
2. **The secrets**: none in the package. The ones that were there are changed.
3. **The drawers**: the private one for what is private, and nothing in the log.
4. **The server**: it checks everything, as if the app did not exist.

And you have done it without a telephone, without running anything, and in the language that you already knew.

Write your five lines in the notebook. The next one is **The Guard That Knocks**: a scanner that says yes or no alone, before a website goes out. (The programs that a tester uses with phones, such as Frida and Drozer, are in **Machines That Believe Everyone**.)
