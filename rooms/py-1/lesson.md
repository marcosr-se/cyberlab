## Why Python?

Security people use Python to write small tools: ten lines that read a log, talk to a service or try a list of things. It is short to write and it is installed almost everywhere.

You know Java, so this room only shows **what is different**. If you have already studied Python, go straight to the exercises.

Press **Start machine**.

## The same program, twice

```
// Java                                      # Python
int total = 0;                               total = 0
for (int i = 1; i <= 3; i++) {               for i in range(1, 4):
    if (i != 2) {                                if i != 2:
        total += i;                                  total += i
    }
}
System.out.println("Total: " + total);       print("Total:", total)
```

Four differences:

| | Java | Python |
|---|---|---|
| A block | between braces `{ }` | **indented**: 4 spaces after a line that ends in `:` |
| End of a line | `;` | nothing |
| Types | you write them | you do not write them, but they exist |
| Where it starts | `main` | in the first line |

`range(1, 4)` gives 1, 2 and 3: the last number is not included, like in `i < 4`.

To run a file: `python3 file.py`. To try things line by line, type `python3` alone. `exit()` leaves.

## Texts and numbers do not mix

```
"7" + "1"         →  "71"        two texts: they are joined
7 + 1             →  8           two numbers: they are added
"7" + 1           →  error       Python does not guess, and Java does
int("7") + 1      →  8           from text to number
str(7) + "1"      →  "71"        from number to text
```

What you read from a file or from the network is always **text**. Forgetting `int( )` is the most common mistake.

[[riddle]]

## Lists, texts and files

```
words = "wind rain light".split()     # ["wind", "rain", "light"]
words[0]                              # "wind"
len(words)                            # 3
"rain" in words                       # True
"ain" in "rain"                       # True: it also works inside a text

for w in words:                       # like for (String w : words)
    print(w)
```

A file is read like this:

```
text = open("codes.txt").read()       # everything in one text
for line in open("station.log"):      # line by line
    print(line.strip())               # strip() removes the end of the line
```

`print(x, end="")` prints with no jump to the next line, like `System.out.print`.

Use `nano file.py` to write, as you did in **Make the Shell Work for You**.

[[codes]]

## Arguments and libraries

`import` brings a library. `sys.argv` is the `args` of Java, with one difference: position 0 is the name of the program, so your first argument is `sys.argv[1]`.

```
import sys
print("I have received", sys.argv[1])
```

[[errors]]

## Dictionaries

A **dictionary** is a `HashMap`: it keeps a value for each key.

```
ages = {"ada": 36, "bruno": 41}
ages["ada"]               # 36
ages["carla"] = 29        # put
ages.get("diego", 0)      # 0: the value to use when the key is not there
for name in ages:         # goes through the keys
    print(name, ages[name])
```

[[top]]

You did the same in **First Shell** with `sort | uniq -c | sort -nr | head -1`. For something quick, the shell is shorter. When the problem has more steps, Python is easier to read.

## When something fails

```
try:
    n = int(text)
except ValueError:            # catch (NumberFormatException e)
    print("That is not a number")
```

[[types]]

## What you can do now

You can read a Python program and write a small one that reads a file, counts and decides. That is enough for the tools of this course.

Write your five lines in the notebook.
