## The blog of Vera

The shop of Lantern was written by you, and you know every line of it. The blog was not. Vera wanted it on a Friday, and on Monday it was there: she installed **WordPress**, chose a design, and added seven extensions.

A program for looking after a website without programming is called a **CMS** (*Content Management System*). WordPress is the most used one, by far: around four of every ten websites. That is good, because thousands of people look at its code. And it is a problem: for whoever attacks, one key opens millions of doors. Nobody has to choose Lantern. A robot tries everybody.

Where do they come in? Hardly ever through WordPress itself. Almost always through:

```
   the extensions   ████████████████████   written by anybody, updated by nobody
   the passwords    ██████                  of an administrator
   WordPress        █                       when nobody has updated it
```

So this room is not about a brilliant flaw. It is about **maintenance**, which is what was missing. In a pentest you would look at the same things, from the other side.

Press **Start machine**. You have a copy of the blog, with its shape and its files. Here nothing runs, so you can open anything:

```run
cd ~/blog
ls site site/wp-content site/wp-content/plugins
```

## What do we have, and since when?

WordPress calls its extensions **plugins**. Each one says its version at the beginning of its file:

```run
grep -r "Version:" site/wp-content/plugins
grep wp_version site/wp-includes/version.php
```

And this is what has been published this month about them:

```run
column -s, -t notices.csv
cat switched-on.txt
```

(The names are invented. The real notices are collected by WPScan, Patchstack and the CVE list.)

You learned to choose in **From CVE to Decision**: seriousness is not everything. Ask three things. *Do we have a version older than the repaired one? Is it switched on? Are they using it already?*

[[first]]

One of the five has a flaw, and in *repaired in* it says **none**. Look at when somebody last touched it:

```run
grep -r "Last change" site/wp-content/plugins
```

There will be no update. Nobody is there. An abandoned extension is replaced or taken away, even if today it still works.

## Switched off is not gone

In the panel, Vera has two extensions *deactivated*. She thinks that they do nothing. But their files are still in the folder, and the web server gives them to whoever asks for their address. If one has a flaw, it still has it.

What is not used is **deleted**. It is the cheapest repair that exists: what is not there has no flaws.

You already know `rm -r FOLDER`. Look twice at the name.

[[unused]]

## Is it still the one that they gave us?

Update closes the door. It does not put out whoever has already come in. So, before you congratulate yourself, look at whether something has changed.

There is a very good trick, because WordPress is the same for everybody. Compare it with the original. In a real one, `wp core verify-checksums` does it with the list of WordPress.org. Here you have the original in `clean`, and `diff` compares two whole folders: `-r` goes into the ones inside, and `-q` only says which files are different.

```run
diff -rq clean site
```

It says two kinds of things. *Only in site*: what is yours, and not in the original, such as your extensions and your settings. *Files … differ*: a file of WordPress that is **not** as it came. There should not be any.

[[changed]]

The second place is the folder of the photos, `uploads`. You know from **Unwanted Guests** why: everybody can write there. In it there should be photos, and never programs.

[[stray]]

## Who has the keys?

The third thing that they leave is a person who does not exist:

```run
column -s, -t users.csv
cat who-writes.txt
```

[[admin]]

You have three traces of the same visit. So it is not a case of maintenance any more. It is an incident, and there is an order: keep first, then close, and then clean. You will do it slowly in **The Worst Morning**. In a CMS there is one more rule. **You do not clean file by file.** You will always leave one. You bring the original of WordPress and of each extension, and from the old one you keep only the photos and the texts, after looking at them.

## Settings that nobody touches

The file `wp-config.php` has the password of the database, and four or five lines that decide a lot. This is how they are written:

```
define( 'NAME', value );
```

| Line | What for |
|---|---|
| `define( 'DISALLOW_FILE_EDIT', true );` | the panel cannot write programs. Whoever steals an administrator does not have the whole server |
| `define( 'WP_AUTO_UPDATE_CORE', 'minor' );` | the small updates, which are the security ones, go in by themselves |
| `define( 'WP_DEBUG', false );` | visitors do not see the errors, with their folders and their names |

And the file itself is only read by its owner and its group: `chmod 640`.

[[config]]

There are two more, which go in the web server: that nothing in `uploads` can run, and that `wp-login.php` has a second step and a limit of attempts.

## Updating without fear

Why was nothing updated? Because one day somebody pressed *update*, and the shop window disappeared. Since then nobody has dared. Fear is cured with order:

```run
cat steps.txt
```

[[order]]

Write next to it the day of the month on which it is done, and who does it. *When somebody has time* is the version of the file that you found.

[[sheet]]

## What you can do now

You can look at a website that you did not write, and in half an hour say what has to be updated today, what can wait, what is not needed, and whether somebody has already been there. It works in the same way with Joomla, Drupal, PrestaShop, a Jenkins or a printer: *what is it, which version, who looks after it, is it as it came?*

The other side, how somebody looks for these doors and tries them, is practised with permission in other places: they are in the page *Practice*, in *Well-known applications*.

Write your five lines in the notebook. The blog has fallen, and it is a machine on the same network as the others. What can be reached from it? In the next room you put a wall behind it: **Through the Wall**.
