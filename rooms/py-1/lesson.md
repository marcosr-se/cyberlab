## Why Python?

Security people use Python to write small tools: ten lines that read a log, talk to a service or try a list of things. It is short to write, and it is installed almost everywhere.

You know Java, so this room only shows **what is different**. If you have already studied Python, go straight to the questions.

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

What changes:

| | Java | Python |
|---|---|---|
| A block | between braces `{ }` | **indented**: 4 spaces after a line that ends in `:` |
| End of a line | `;` | nothing |
| Types | you write them | you do not write them, but they exist |
| Where it starts | `main` | in the first line |
| Add one | `i++` | `i += 1`. There is no `++` |
| Otherwise | `} else {` | `else:` |
| A comment | `//` | `#` |

`range(1, 4)` gives 1, 2 and 3: the last number is not included.

`print(a, b)` writes both things, with a space between them.

## Two ways to use it

| You type | It does |
|---|---|
| `python3 file.py` | runs a file |
| `python3` | opens Python, to try things line by line |

```
student@target:~$ python3
>>> 7 + 1
8
>>> exit()
student@target:~$
```

Look at the prompt: `>>>` means that you are talking to Python, and not to the shell. `exit()` takes you back.

Try the lines of the next steps there. After an indented block, press Enter on an empty line to run it.

## Texts and numbers do not mix

```
"7" + "1"         →  "71"        two texts: they are joined
7 + 1             →  8           two numbers: they are added
"7" + 1           →  error       Python does not guess, and Java does
int("7") + 1      →  8           from text to number
str(7) + "1"      →  "71"        from number to text
chr(70)           →  "F"         from the code of a letter to the letter
```

To compare, use `==`, also with texts: there is no `equals`. But a text is never equal to a number: `"7" == 7` is `False`.

What you read from a file is always **text**. Forgetting `int( )` is the most common mistake.

[[riddle]]

## Lists

```
words = "wind rain light".split()     # ["wind", "rain", "light"]
words[0]                              # "wind"
len(words)                            # 3
"rain" in words                       # True
"ain" in "rain"                       # True: it also works inside a text

for w in words:                       # like for (String w : words)
    print(w)
```

`split()` cuts a text at the spaces and gives you a list.

`print(w, end="")` writes with no jump to the next line, like `System.out.print`. Finish with an empty `print()`, or the prompt will appear on the same line as your text.

## Your first program with a file

```
text = open("codes.txt").read()       # everything in one text

for line in open("station.log"):      # line by line
    print(line.strip())               # strip() removes the end of the line
```

Write your programs with `nano file.py`, as in **Make the Shell Work for You**: Control+O and Enter to save, Control+X to leave. Indent with the space bar and not with Tab, because Python does not accept a mixture.

When something is wrong, Python stops and shows a long message. Read **the last line** first: it says what happened.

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

max(ages, key=ages.get)   # "bruno": the key with the highest value
```

An empty one is `ages = {}`.

To count, add one to what there was: `n[ip] = n.get(ip, 0) + 1`. And a list can be made in one line, with a condition: `[name for name in ages if ages[name] > 30]` gives the **names**, and not the numbers.

A value can also be a list, or another dictionary. Many records arrive like this, in a format called **JSON**, and Python turns it into the same two things. Go in from the outside, one step at a time:

```
e = {"host": "pc-4", "disk": {"free": 12, "parts": ["C", "D"]}}
e["disk"]                 # the dictionary that is inside
e["disk"]["parts"]        # ["C", "D"]
e["disk"]["parts"][0]     # "C": lists begin at 0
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

Write your five lines in the notebook. Next comes **Small Tools, Big Help**: your own programs, talking through the network.
