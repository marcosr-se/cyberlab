## A laptop with good passwords

On Monday morning a laptop is missing. Its password was long. The firewall was perfect. Somebody picked it up and carried it to a car.

Whoever can **touch** a machine needs no flaw in its programs. They unplug it, open it, put a USB stick in it, or take it home. An attack that begins with the body and not with the network is called a **physical attack**.

Lantern has two buildings: the office, and the workshop on the other side of the city, 25 minutes by car. There are five doors, and each one opens with a card. Press **Start machine**. You have the week before that Monday:

```run
cd ~/doors
ls
column -s, -t roles.csv
```

| File | Who writes it |
|---|---|
| `badge.log` | the readers: which card asked, and if the answer was `yes` or `no` |
| `contact.log` | a magnet on each door: when it was **really** open, and for how long |
| `camera.log` | the camera of the front door, which counts the people who come **in** |
| `visitors.csv`, `keys.csv`, `desk.txt` | people, by hand |

Remember this table. Each one sees a different thing, and today's work is to make them disagree.

## From the street to the server

A building is protected like a network: in layers. No layer is perfect, and each one gives time to the next one.

```
  street ─► fence, light ─► bollards ─► guard ─► two doors ─► card ─► sensors, camera ─► locked cabinet
            "not here"     "no cars"  "who are   "one at     "you      "somebody is      "not even
                                       you?"      a time"     may"      there"            inside"
```

| Control | What it is for | It cannot |
|---|---|---|
| **fencing** | says where your land begins, and makes climbing slow | stop somebody with a ladder and time |
| **lighting** | nobody likes to work in the light. And the camera sees something | do anything alone |
| **bollards** | short strong posts: no car goes through the glass | stop people. They walk between them |
| **security guard** | the only one who asks, understands a story and decides | be in two places. And a good story works on them too |
| **access badge** | a card with a photo or a chip: *this one may* | know who is holding it |
| **access control vestibule** (*mantrap*) | two doors with a small space between. The second one opens when the first one has closed, with one person inside | work without queues at nine in the morning |
| **video surveillance** | tells you what happened, and discourages a little | stop anybody |

So ask of each one: does it **discourage**, **stop**, **delay** or only **tell**? If all of yours only tell, you will have a very good film of the theft.

(In Spain, the recordings of the cameras are deleted within one month, unless they show a crime, and there must be a sign that says who is filming. It is personal data.)

When the building is empty, the **sensors** look after it. Each kind notices a different thing, and is fooled by a different thing:

| Sensor | It notices | Where, and what fools it |
|---|---|---|
| **infrared** | the warmth of a body that moves | an empty room. A heater or the sun gives false alarms |
| **pressure** | weight that arrives or that goes away | under a carpet, or under a valuable thing |
| **microwave** | movement, with radio waves that come back | big places. It goes **through** thin walls, so it also notices the neighbour |
| **ultrasonic** | movement, with a sound that is too high for you | one closed room. Air that moves, such as a fan, wakes it up |

A sensor is also a cheap computer: an old program, a radio, a battery. If it is silent, does it mean *nobody*, or *I am dead*? A good one says *I am alive* every few minutes, and its silence rings.

[[sensors]]

## The door that nobody opened

A **lock and key** is an old friend with three weak points: somebody can **pick** it (open it with tools, almost without a mark), **copy** the key in ten minutes at the market, or simply **not give it back**. A key does not say who used it, and you cannot switch it off.

That is why there is a **key register**: which key, which door, who, when it was given and when it came back. When one is missing, you do not look for the key. You **change the lock**.

The card repairs all that: it has an owner, a record, and a switch. But a door can also be opened with a crowbar. That is **forced entry**, and the reader sees nothing, because nobody asked it. The one that knows is the magnet:

```run
head -4 badge.log contact.log
```

From inside, people press a button. It is in `badge.log` too, as `button`. So **each time that a door was open, there must be a line that says why**. This makes two lists with the same three columns, for the front door, and compares them:

```run
grep front-door badge.log | grep ' yes' | cut -d' ' -f1,2,3 | sort -u > ~/allowed.txt
grep front-door contact.log | cut -d' ' -f1,2,3 | sort -u > ~/opened.txt
diff ~/allowed.txt ~/opened.txt
```

Nothing. That is good news: the two tell the same story. There are four doors more.

[[forced]]

And after a forced door? First, **people**: nobody goes in alone to look. Then you touch nothing, take photos, call the police, and look at what is missing **and at what is new**. A thief takes a laptop. A spy leaves a small box behind a printer.

> A second signal is worth looking at: `contact.log` also says for how long. A door that was open for 40 minutes was not forced. Somebody held it open with a box, and went to look for pallets.

## One card, two people

It is 08:15 and raining. Nina opens with her card, and behind her comes a man with two coffees and a smile. She holds the door. Of course she does: she is a polite person.

It is called **tailgating** when she does not notice, and people also say **piggybacking** when she lets him in. Here the card worked perfectly. The record says *Nina*, and it is true. It is only not **all** the truth.

Who can see it? Somebody who counts heads:

```run
head -3 camera.log
cut -d' ' -f4 camera.log | sort | uniq -c
```

Careful. Two people in the same minute is not a crime. Two friends arrive together, and each one touches the reader. A visitor comes in with the person who receives them, and has a card of their own. What you look for is **more heads than cards**.

[[tail]]

A vestibule stops it, and a guard notices it. What costs nothing is a habit, and it needs the director to say it aloud: *here, asking "can I see your card?" is polite.* Then Nina does not have to choose between security and good manners.

## A card is a number

What does your card say to the reader? In many old ones, only this: *I am 4711*. It says it to **anybody** who asks, from a few centimetres. Whoever hears the number can put it in another card, and the reader cannot tell the two apart. That is **card cloning**.

| What happens to an **access pass** | What you see | What closes it |
|---|---|---|
| it is **lost** | nothing, until somebody finds it | switch off that number, the same hour. So losing it must be easy to say |
| it is **lent** | a person in the office who is on holiday | one person, one card, and no punishment for forgetting it at home: a card for the day |
| it is **copied** | the same number in two places at once | cards that **prove** a secret without saying it, and the number switched off |

Modern cards do the third one with encryption: the reader sends a different question each time, and only that chip knows the answer. But read the name well. The most used one of all, *MIFARE Classic*, has had broken encryption since 2008, and it is still in hotels and offices. So ask which one, and not only *is it encrypted?*

The two buildings are 25 minutes away. These are the cards that opened the workshop:

```run
grep workshop-door badge.log | grep card
```

Take each one, and look at what it did before. You are looking for a person who drives too fast.

[[copied]]

**Visitors** also have cards. At Lantern there is a small window beside the front door, with a book: name, who receives them, the hour in, the hour out. They get a card for the day, and somebody goes with them **all the time**. When they leave, the card goes into a box, and the box writes `returned`.

```run
column -s, -t visitors.csv
```

Two of them did not write the hour out. One was in a hurry. And the other one?

[[visitor]]

## Eyes, bins and false pieces

Some attacks do not open any door. They stand beside you:

| | How it works | The sign | What closes it |
|---|---|---|---|
| **shoulder surfing** | somebody reads your screen or your fingers. Also with a telephone, from the next table | a person who is too near, a window behind you | turn the screen, a **privacy filter** (dark from the side), a hand over the PIN, lock it when you stand up |
| **dumpster diving** | they read what you throw away | an open container, full of paper | a shredder, and a closed box for paper |
| **skimming** | a false piece on top of a **card reader** copies the card, and a small camera or a false keyboard takes the PIN | the piece is thicker, loose, of another colour; it is not like the photo | look at it and pull it every morning. Pay with the chip or by touch, and not with the stripe |

(On a website there is also a *skimmer*: a script on the page where you pay. The same idea, without plastic.)

If you find a false piece, **do not take it off and throw it away**. Nobody pays there any more, you take a photo, and you call the bank that owns the reader, and the police. It is evidence. Somebody will also come back for it.

And an attack can go against the **place** itself, with nobody inside: the air conditioning switched off, water, a cable cut in the street. It is an **environmental attack**. The box with the electricity also needs a lock.

[[eyes]]

## The door that you cannot see

A radio goes through the wall. So each thing with a radio is a door to the street, and you cannot see it. These are the **signal-based** ways in:

| | From how far | What can go wrong | What closes it |
|---|---|---|---|
| **Bluetooth** | about ten metres, and more with a good aerial | **bluejacking**: a stranger **sends** you messages. **Bluesnarfing**: a stranger **takes** your contacts and files, from an old device with flaws | off if you do not use it, not **discoverable**, updated. Say no to a pairing that you did not begin |
| **NFC** (*near-field communication*) | some centimetres: paying, new cards | **reading** a card through a pocket, or a **relay**: two people carry the conversation of your card to a reader in another place | a limit for each payment, the PIN or your finger on the phone, a cover for the card |
| **RFID** | from centimetres to metres: cards for doors, labels for pallets | a number that is copied | cards that prove a secret |
| **remote controls** (*radio frequency*, RF) | tens of metres: garages, alarms | the old ones always send the same word. Whoever records it, repeats it: a **replay** | a **rolling code**: each word is good only once |

Bluetooth devices meet in a ceremony called **pairing**. The two agree on a key. If both show the same six digits, and you **look** at them, nobody is in the middle. A headset has no screen, so it accepts whoever comes: do it at home, and not in the airport.

And there is an attack that works against all of them: **jamming**. Somebody makes so much noise that nobody can hear. No secret is stolen. The alarm of the window shouts, and the shout does not arrive. The answer is a cable for what matters, and an alarm that rings when it hears **nothing**. (To jam is a crime in most countries, also *only to try*.)

The small things of a house or a warehouse speak low and cheap: **Zigbee**, or **Bluetooth Low Energy** (BLE). They encrypt. Their weak moment is the first one. Many Zigbee networks give the key to a new lamp with the protection of another key that is in the manuals, the same for the whole world. So you open the network only while you add something, and you use the code of the box (*install code*) if there is one.

[[radio]]

## The Wi-Fi of the car park

In **The Map of a Company** you chose between one password for all and one account for each person. There is one decision more, the age of the language:

| | What it is worth |
|---|---|
| **WEP** (1997) | nothing. Broken since 2001. It is a curtain |
| **WPA** (2003) | a patch for old machines. Nothing today, either |
| **WPA2** (2004) | good encryption. But in *Personal*, whoever records **one** greeting can try passwords at home, millions of them, and you will never know. So the password has to be long |
| **WPA3** (2018) | *Personal* uses another greeting, **SAE**. Nothing to take home: each guess has to be made here, in front of you |

WPA3 repairs a second thing. In the old networks anybody could shout *disconnect!* in the name of your access point, and the phones obeyed. Now these messages are signed: *protected management frames*. In WPA2 they exist too, and often they are switched off.

And there is a little button that ruins all of it. **WPS** lets a printer in with a PIN of eight digits, and not with your password. The access point checks it in two halves, so there are 11,000 possibilities, and not a hundred million. Switch it off.

Two false friends, and the exam wants to hear the difference:

- **Rogue access point**: it is plugged into **your** network, and nobody gave permission. Often it was a colleague who wanted better Wi-Fi in the kitchen. It opens a door in your wall.
- **Evil twin**: it is **not** in your network. It has the name of yours, and waits for your phones.

How do you know how far you can be heard? You walk around with a laptop and write down the strength. It is a **site survey**, and its drawing is a **heat map**. This is the one of Lantern (nearer to zero is stronger):

```
        car park            │  office               meeting room      warehouse
   ┌────────────────────────┼──────────────────────────────────────────────────┐
   │   ▓▓▓▓▓  -51           │ ▓▓▓▓▓ ap-1 -38       ▒▒▒ -64           ░ -83     │
   │   ▓▓▓▓   -55           │ ▓▓▓▓▓      -42       ▒▒  -68           · -88     │
   └────────────────────────┼──────────────────────────────────────────────────┘
        nobody of ours      │ ap-1 is beside the wall of the street
```

At about -70 people begin to complain. So this network is excellent in the car park, and it does not arrive in the warehouse. And this is its page of settings:

| | Setting | Now |
|---|---|---|
| 1 | main network | WPA3, each person with their account |
| 2 | visitors | a network of their own, which only goes out to the internet |
| 3 | WPS | on |
| 4 | network of the old barcode readers | WEP |
| 5 | page of the administrator | only from the computer of Ada |
| 6 | protection of the management messages, on the network of the visitors | off |
| 7 | updates | by themselves, on Sunday night |
| 8 | power of `ap-1` | maximum |

[[wifi]]

## Put the list right

The locksmith has already repaired the door that was forced. Now the lists:

```run
cat desk.txt
column -s, -t cards.csv
column -s, -t people.csv
column -s, -t keys.csv
cat locks.csv
```

`cards.csv` says who may open what, and if the card is `on` or `off`. In `locks.csv` you write `change` where the lock has to be changed. A lock costs 140 euros, and all its good keys have to be made again, so only where it is necessary.

`nano cards.csv` opens the list. Do not delete any card: the records still speak of it.

[[lists]]

Did you see how many of these had nothing to do with a clever attacker? A bus, a colleague who left, a favour. It is the same review as in **Who Still Has a Key?**, and this time the keys weigh something.

## Three thousand euros

Vera has read your list. She has 3,000 euros, and a catalogue with a photo of a camera on each page.

| | Price |
|---|---|
| four cameras more, inside | 1,600 € |
| cards that prove a secret, for everybody, and new readers | 1,900 € |
| a vestibule in the front door | 14,000 € |
| moving `ap-1`, and one more access point for the warehouse | 350 € |
| two privacy filters, a shredder, a closed box for paper | 300 € |
| an alarm that calls Ada when a door opens without a card, or stays open | 400 € |
| half an hour with everybody, with coffee: *can I see your card?* | 60 € |

[[last]]

## What you can do now

You can read a building as you read a network. You put two records side by side and see the door that was forced, the head without a card, the card that is in two places and the visitor who is still inside. You know what each sensor notices, and what a radio says to the street.

Write your five lines in the notebook. Tonight, look at your phone: which old Bluetooth devices does it still know? And when you pay tomorrow, pull a little on the card reader.

All these cards that *prove a secret* have a key inside. Who makes it, and what happens on the day when it is lost? Next, **The Life of a Key**. (And the words of today are waiting, with all the others, in **The Words of the Exam**.)
