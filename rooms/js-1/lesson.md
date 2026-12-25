## The bank is on the telephone

It is Monday, and the bank has called Vera:

> *Three of your customers have a problem. Somebody has bought telephones with their cards. The three of them had paid in your shop.*

Ada has looked at everything. Nobody has entered the server. The database does not even have the cards. The program of Leo has not changed. The logs are clean.

She is right in everything, and the cards left from the page of the shop. How?

```
 the server of Lantern  ──►  gives the page           nothing strange here
                                  │
 the browser of Lola    ──►  RUNS the programs of the page,
                             reads what Lola writes in the boxes,
                             and can speak with the whole world
```

You know from **Someone Else's Script** that a page can bring programs, and that they run in the browser of the visitor. The page of payment brings **six**. Press **Start machine**, and look at them:

```run
cd ~/shop
grep "<script" pay.html
```

Two are files of the shop. The other four come from `cdn.brightwidgets.example`, a company that makes small things for websites: a chat, a map, some statistics. If somebody changes one of those files **there**, the shop does not notice, and all its customers run it.

It is an old trick. In 2018 it happened to Ticketmaster, with the chat of another company. A program that copies cards in a page is called a **skimmer**, like the false slots on cash machines.

> The company, the names and the programs are invented. What was put in the file cannot send anything: the piece that sends does not exist.

## A photo every night

Ada has a small program that nobody had looked at. Every night at three, it downloads the six files as a customer would, and it writes the hash of each one:

```run
head -6 hashes.txt
```

```
2027-06-25 cart.js 216974b33558f3545deede0b9d06218f6e7f…
└───1────┘ └──2──┘ └────────────────3─────────────────┘
    day      file     its hash, as in Hashes, Keys and Certificates
```

If the file is the same, the hash is the same. If somebody touches one letter, it is another one. That is all that you need to find a file that has changed, among a hundred and fifty lines.

But a file can also change because somebody has worked. That is why there is a notebook:

```run
cat changes.txt
```

[[file]]

And since when? The hash that you are looking for is in the last night. Look for its first time.

[[day]]

The files of today are in the folder `now`. The ones that Nina read and approved are in `approved`. So you can already see the size of the problem, one line:

```run
wc -l now/* approved/*
```

## JavaScript for somebody who knows Java

They only have the *Java* of the name in common. But you can already read three quarters of it: `if`, `for`, `return` and `{ }` are the same. This is the rest:

| JavaScript | In Java |
|---|---|
| `const x = 3;` `let y = 4;` `var z = 5;` | a variable, without saying its type. `const` is `final` |
| `["a", "b"]`, and `list[0]` | a list. It begins at 0, as always |
| `{ name: "Lola", city: "Cadiz" }` | an object without a class: more or less a `Map` with nice writing |
| `lola.name` and `lola["name"]` | **the same thing**, written in two ways |
| `undefined` | *there is nothing here*. It is not an error |
| `function (x) { return x + 1; }` | a lambda: `x -> x + 1`. A function is a value, like a number |
| `(function (d) { … })(document)` | a function that is made and called at the same time |
| `text.includes("a")` | `text.contains("a")` |
| `for (const key of Object.keys(x))` | `for (String key : x.keySet())` |
| `typeof x === "object"` | what type is it? As `instanceof`, with the name in a text |
| `JSON.parse(text)` | makes an object from a text in JSON |
| `const { merge } = require("./prefs.js")` | an `import` of one function of another file |

And a few things that only exist in a browser:

| | |
|---|---|
| `document` | the page, as an object |
| `document.getElementById("pay-form")` | the tag of the page that has `id="pay-form"` |
| `document.getElementsByName("card")[0].value` | what somebody has written in the box with that name |
| `form.addEventListener("submit", f)` | when somebody sends that form, call the function `f` |

Now read a good one. It is the program of the button *Pay*:

```run
cat approved/pay.js
```

## Small is not hidden

Look at one that nobody has changed, and that is approved:

```run
cat approved/slider.min.js
```

It looks terrible, and it is honest. They took out the spaces and made the names short, so that it travels faster. It is called **minified**, and half of the internet is like this. It hides nothing: the texts can be read, `keydown`, `.slide`.

**Obfuscated** is another thing: somebody has worked so that you do not understand it. Four tricks do almost everything:

| The trick | An example | It says |
|---|---|---|
| each letter as a number | `"\x4c\x61\x6d\x70"` | `Lamp`. After each `\x`, the code of a letter |
| the same, with a function | `String.fromCharCode(76, 97, 109, 112)` | `Lamp` |
| Base64 | `atob("TGFtcA==")` | `Lamp`. `atob` is `base64 -d`, and `btoa` is the opposite |
| a list of texts, and then only positions | `_0x3f[2]` | the third text of the list called `_0x3f` |

With them, `document.cookie` ends as `document["\x63\x6f\x6f\x6b\x69\x65"]`. It is the same thing.

> **A strange file is not a guilty file.** Some companies obfuscate their honest programs, so that nobody copies them. But in a payment page, a file that you cannot read is a file that you do not approve.

## Never run it to know what it says

This is the golden rule of the trade. If you open the page to see what the program does, it does it.

Each of those texts can be read alone, without the program around it. `node` runs JavaScript in the terminal, without a browser. With `-p` it writes the value of what you give it, as `jshell` does in Java:

```run
node -p '"\x4c\x61\x6d\x70"'
node -p 'String.fromCharCode(76, 97, 109, 112)'
echo "TGFtcA==" | base64 -d
```

Give it **only the text**: the quotes and what is between them. Never a piece that calls something that you do not know.

There is a fifth trick, a program that is kept inside a text:

```
eval(atob("YWxlcnQoMSk="))
└─┬─┘
runs the text that it receives, as a program
```

For that one there is a classic: copy it apart, and change `eval` for `console.log`, which only writes. The last step does not run any more. **It shows itself.** The thing has often another layer inside, and you do the same again.

## Read it backwards

First, put it in order. In your browser there is a button for it: F12, *Sources*, and the button `{ }`. Here you have a small one, `unfold`. It reads the program, and it does not run it:

```run
unfold approved/slider.min.js
```

Do it with the file that you have found. What was honest comes first. The guest is below.

Do not read from the beginning. As in **Reading Code for Trouble**, go to **what hurts** and walk back. In a page, that is what goes out. In a real one you would see `fetch(…)`, or a photo whose address has data in it. Here it is the last call, to a function that does not exist.

And write next to each strange name what it is, on paper: `_0x7a10` is `document`. After four or five names, the rest falls.

The first `if` of the guest is the cleverest part. It looks for a cookie, and if it finds it, it goes home with `return`. That is why nobody at Lantern has ever seen anything.

[[quiet]]

Now the last call. It receives two things: where to, and what. The address is cut in two, and the pieces are in the list. Join them **before** you decode them, in the order in which the program does it. Alone, the second one says nothing.

[[host]]

That name is an indicator. Ada looks for it in the network of the office, and she blocks it. But the customers are in their homes, and there you do not block anything. For them there is only one place to act: the page.

## A mark for each file

You need two things from the browser of Lola: that it does not run a file that has changed, and that the page cannot speak with strangers.

**First: the hash, inside the page.** It is called *Subresource Integrity*. The first of the four already has it:

```run
grep slider pay.html
openssl dgst -sha256 -binary approved/slider.min.js | base64
```

| Piece | What it does |
|---|---|
| `integrity="sha256-…"` | the browser downloads the file, calculates its hash, and compares. If it is another one, **it does not run it** |
| `crossorigin="anonymous"` | asks the other website for permission to look inside the file. Without it, the browser cannot compare, and refuses it |

It is the hash that you know, written in Base64. `-binary` gives the bytes of the hash, and not its letters. You will also see `sha384`, which is the same with a longer number.

It has a price. The day that Bright Widgets improves its chat, the chat disappears from your page until you read the new one and change the mark. In a page of payment, **that is what you want**.

**Second: the policy.** You know `Content-Security-Policy` from **Someone Else's Script**. It can also be written in the page, before the programs, and today it says `default-src *`: anything, from any place. The rules are separated with `;`:

| Rule | About |
|---|---|
| `script-src` | where programs may come from |
| `connect-src` | who the programs may speak with |
| `img-src` | where photos may come from. A photo with data in its address is a letter |
| `default-src` | all the ones that you do not mention |

After each one, the places: `'self'`, which is this website, and addresses such as `https://maps.example`.

> `default-src` does not cover the forms. For them there is `form-action 'self'`.

[[wall]]

The rules for shops that take cards (PCI DSS) ask for this since 2025: a list of all the programs of the payment page, why each one is there, and an alarm if one changes. The first question of that list is the best one. **What does a map do in a page of payment?**

## The text that the server never sees

While you were looking, Nina asks you about another page. Iker can send a link with his present, and the page says who it is for:

```
https://shop.lantern.example/gift.html?back=/lamps#to=Noa
                             └───────┬───────────┘└──┬──┘
                          this goes to the server    this stays in the browser
```

Everything after the `#` is a note of the browser for itself. **It never travels.** The program of the page reads it, and writes the name:

```run
cat gift.js
```

`location` is the address of the page. `location.hash` is the piece from the `#`, and `location.search` is the piece from the `?`. `URLSearchParams` takes a value out of the second one, and `decodeURIComponent` opens the `%3C`.

Do you remember the two kinds of XSS, stored and reflected? There the server put the text in the page, and `Web.escape` was the repair. This is the third one, **DOM XSS**: it is born and it dies in the browser. (The *DOM* is the page as an object, `document`.)

```
 reflected    link ──► server ──► page made with the text ──► browser
 DOM          link ──────────────────────────────────────────► browser
                                                          the page does it to itself
```

The server gives the same file to everybody. Its code is perfect, and there is nothing to escape in it.

[[log]]

So nobody will find it in the records. It is found **by reading**.

## Where it enters, and where it falls

It is the walk of **Reading Code for Trouble**, with other names. A **source** is where a stranger speaks. A **sink** is a place that can hurt:

| Sources | Sinks | What they do |
|---|---|---|
| `location.hash` | `element.innerHTML = …` | reads the text as HTML |
| `location.search`, what comes after the `?` | `document.write(…)` | the same |
| `document.referrer`, the page that you come from | `eval(…)` | runs the text |
| the messages of other windows | `link.href = …` | with `javascript:`, it runs when you press it |

There is one that is a classic misunderstanding. Somebody tries a `<script>` with `innerHTML`, nothing happens, and they say that it is safe. It is true that the browser does not run that one. But there are other tags that can run something without that word, such as a photo with an attribute that says what to do **if the photo fails**.

In `gift.js` there are two sources and two sinks. Each one has its repair:

| For | Write | Why |
|---|---|---|
| a text | `element.textContent = text` | it is only text, whatever it has. You do not even have to escape |
| an address | `new URL(text, shop).origin === shop` | it asks the browser itself: *starting from my shop, where would this end?* |

The **origin** is the beginning of an address: `https://shop.lantern.example`. The second repair is better than looking at how the text begins, because `/lamps` begins with a `/`, and `//somebody.example` does too. And that one is another website.

[[page]]

## Where does the text land?

You have now seen all the places. This is the complete table, and it is worth copying into your notebook:

| It lands in | It looks like | It needs |
|---|---|---|
| between two tags | `<b>TEXT</b>` | escape: `Web.escape`, or `textContent` |
| an attribute | `value="TEXT"` | escape, **and the quotes** |
| an attribute without quotes | `value=TEXT` | put the quotes. A space is enough to get out |
| the address of a link | `href="TEXT"` | first a list of what is allowed, and then escape |
| a piece of an address | `/search?q=TEXT` | `encodeURIComponent(text)`, which writes the `%3C` |
| inside a program | `<script>let n = TEXT</script>` | do not put it there. Leave it in an attribute, `data-name="TEXT"`, and let the program read it |
| inside `onclick="…"` | | the same: do not |

[[places]]

## The one who is behind everybody

The last one only exists in JavaScript. The shop keeps the preferences of each customer: colours, language, size. They arrive as JSON, and they are put on top of the ones of the shop. The whole program:

```run
cat prefs.js
```

And this is what happens to Lola, who has done nothing:

```run
cat behind.js
node behind.js
```

Lola is an admin now. Nobody has touched `lola`. To understand it you need one idea.

In Java, every object has a class behind it, and `Object` is behind all of them. In JavaScript there are no classes at the bottom: behind each object there is **another object**, its **prototype**.

```
 lola = { name: "Lola" }             lola.admin?   I do not have it. I ask behind me
    │ behind
    ▼
 the prototype of all of them        admin: true   ◄── somebody has written here
    ▲
    │ behind
 tom, the basket, the settings …     and now all of them say yes
```

| Java | JavaScript |
|---|---|
| nobody can add a field to `Object` while the program runs | the prototype is an object like any other one, and **it can be written** |
| | you get to it from any object, with `x.__proto__`, or with `x.constructor.prototype` |

Now read the loop of `merge` with the key `__proto__` in your hand. `base["__proto__"]` exists: it is the one who is behind everybody. So the program goes inside, happily, and copies `admin` there. It is called **prototype pollution**, and it lasts until somebody restarts the program.

It is the mistake of **APIs Without a Face**, only what may change comes in, with a much bigger bill.

| Repair | When |
|---|---|
| jump over the keys `__proto__`, `constructor` and `prototype` | in a loop like this one. In JavaScript `continue` is as in Java |
| only the keys that the shop already has: `Object.hasOwn(base, key)` | the best one, when you know which ones there can be. It is a small schema |
| `Object.create(null)`, an object with nobody behind | when the keys are written by strangers |
| `new Map()` | the same, and it is the one that you know from Java |

And the usual advice: do not write `merge` by hand. The known libraries had this same flaw, and they repaired it years ago. So look at **which version** you have.

[[merge]]

```run
node behind.js
```

## The other side

In the **Web Security Academy**, four labs. For the first three, the whole job is F12: look for your word in the page, and see where it has landed:

1. [DOM XSS in document.write sink using source location.search](https://portswigger.net/web-security/cross-site-scripting/dom-based/lab-document-write-sink): it lands in an attribute, and you have to get out of its quotes
2. [DOM XSS in innerHTML sink using source location.search](https://portswigger.net/web-security/cross-site-scripting/dom-based/lab-innerhtml-sink): the classic misunderstanding of before
3. [DOM XSS in jQuery anchor href attribute sink using location.search source](https://portswigger.net/web-security/cross-site-scripting/dom-based/lab-jquery-href-attribute-sink): the button *back*
4. [DOM XSS via client-side prototype pollution](https://portswigger.net/web-security/prototype-pollution/client-side/lab-prototype-pollution-dom-xss-via-client-side-prototype-pollution): more difficult. Write a property on the one who is behind, and look for the program that reads it

In the fourth one the page explains the way with DOM Invader, a tool of the browser of Burp. Try it by hand first, with the console of F12.

Their topics, if you want more: [DOM-based vulnerabilities](https://portswigger.net/web-security/dom-based), [Cross-site scripting](https://portswigger.net/web-security/cross-site-scripting) and [Prototype pollution](https://portswigger.net/web-security/prototype-pollution).

## Tell Vera

Vera has to answer the bank, call people, and write to Bright Widgets. She does not know what a script is, and she does not need to.

Think about the dates. Ada's program looks **at three in the morning**. If the new hash is there one night, when did they change the file?

[[vera]]

## What you can do now

You can open a file that nobody wants you to read, and read it without running it. And you look at a page as something that happens in the house of your customer:

1. **Who writes the programs of this page?** The ones of others, with their mark. In the page of payment, the fewer the better.
2. **Who may it speak with?** The policy says it.
3. **Where does a text enter, and where does it fall?** `textContent`, and `origin` for the links.
4. **Who writes the keys of my objects?**

And this was the last room of the web. In the first one, you did not know what a cookie was.

Write your five lines in the notebook. There are two roads from here. **Gate 5: The Audit** is the exam of this stage, if you have not done it yet. And in **Capstone Code: Real World** there is no invented shop any more: it is your own project.
