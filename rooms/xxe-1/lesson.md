## Those are not my conditions

The suppliers of Lantern Supplies send their offers as files. Anna, of *Rope and Sons*, telephones:

> *In my offer, the conditions are in another file, as always. My program puts them in by itself. But in your page I do not see my conditions. I see something that begins with* "Only for us"*…*

Press **Start machine**. The offer of Anna is in the machine. Look at it:

```run
cat /root/files/anna.xml
```

Send it to the shop, as she did. You know `curl -F` from **Unwanted Guests**:

```run
curl -s -F "offer=@/root/files/anna.xml" http://localhost/offer
```

[[percent]]

## XML, in one minute

It is a way of writing data with tags, like HTML, but you choose the names:

```
<offer>
  <from>Anna, of Rope and Sons</from>
  <what>40 metres of rope</what>
</offer>
```

You will find it where you do not expect it: a Word document is a set of XML files inside a ZIP, and a drawing in SVG is XML. So are the settings of many Java programs.

In HTML you have already seen `&lt;` and `&amp;`. They are abbreviations: *in my place, put* `<`. They are called **entities**. And in XML, **each document can invent its own**, in a part at the beginning, the `DOCTYPE`:

```
<!DOCTYPE offer [
  <!ENTITY me "Rope and Sons">            when you see  &me;     put this text
  <!ENTITY terms SYSTEM "terms.txt">      when you see  &terms;  put what is in this FILE
]>
```

The second one is the one of Anna. It was invented in the nineties, when a document and its reader lived in the same computer. In hers, it brings her conditions.

[[system]]

And the word after `SYSTEM` can be any file that the shop can read, or an address: `http://…`. This is **XXE**, *XML eXternal Entity*. You know the two halves already: **Reading the Wrong File** and **The Obedient Server**. Now it is a document that gives the order.

## Tell the reader

This is what reads the offers:

```run
grep -A 4 "Document readOffer(" /srv/site/App.java
```

There is no mistake in these lines. The reader of Java does what the standard says, and the standard says that it has to go for the file. That is why there are so many programs with this flaw: nobody has forgotten anything. **You have to know that it exists, and turn it off.**

| The idea | Why it is not enough |
|---|---|
| look for the word `ENTITY` in the file | a file can be written with other kinds of letters. You will see one in a moment |
| take the entities out with `replace` | you would be reading XML by hand, and it is much more difficult than it looks |
| **a switch of the reader: no `DOCTYPE`** | an offer does not need one. Without a `DOCTYPE` there are no entities to invent |

The switch has a very long name. It looks like an address, and it is only a name:

```java
factory.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
```

It has to be there **before** `newDocumentBuilder()`.

[[offer]]

And Anna? She has to send her conditions inside the offer. Tell her. It is much better than reading her the ones of the shop.

## The same mistake, in another drawer

The suppliers also send their logo, and the page shows its title. A logo in SVG is XML:

```run
cat /root/files/rope.svg
```

It has a `DOCTYPE` too, but look at it: it does not invent anything. Many drawing programs write that line always. If you use the same switch here, you leave out half of the suppliers.

And the program does not use the same reader:

```run
grep -A 5 "String readTitle(" /srv/site/App.java
```

Java has several readers of XML, and **each one has its own switch**. For this one, there is one that says *if there is a DOCTYPE, jump over it, and do not obey it*:

```java
factory.setProperty(XMLInputFactory.SUPPORT_DTD, false);
```

[[logo]]

> When you find this flaw in a program, never repair only the line that you have seen. Look for all the readers: `DocumentBuilderFactory`, `SAXParserFactory`, `XMLInputFactory`, `TransformerFactory`. And if you can choose, for something new use JSON. It does not have this part.

## What has come in

The shop keeps the files that arrive:

```run
cd /srv/received
grep -l ENTITY *
```

`-l` writes only the names of the files. There are three, and the three are honest. Two of them invent an abbreviation with their own name, and the other one does the same as Anna.

But that is only what `grep` can see. Letters can be kept in a file in several ways. In the most common one, each letter of English takes one byte. In another one, **UTF-16**, each letter takes two, and for `grep` it is as if there were something between each letter and the next one:

```
 usual      E  N  T  I  T  Y
 UTF-16     .E .N .T .I .T .Y        grep ENTITY does not find it
```

`file` tells you which one each file uses. And `iconv` changes from one to another:

```
iconv -f UTF-16 -t UTF-8 FILE
      │         └─ to the usual one
      └─ from this one
```

[[supplier]]

[[secret]]

[[alarm]]

## The other side

In the **Web Security Academy**, two that you already understand:

1. [Exploiting XXE using external entities to retrieve files](https://portswigger.net/web-security/xxe/lab-exploiting-xxe-to-retrieve-files)
2. [Exploiting XXE via image file upload](https://portswigger.net/web-security/xxe/lab-xxe-via-file-upload)

In the first one there is no file to send: the XML goes in the body of a request. Look for it in the history of Burp.

[[outside]]

## What you can do now

You know that a document can give orders, and that the reader obeys if nobody has told it not to. When you see a program that accepts files, you will ask which ones of them are XML inside.

Write your five lines in the notebook. The next room is **Objects You Should Not Trust**: other files that do things when somebody opens them.
