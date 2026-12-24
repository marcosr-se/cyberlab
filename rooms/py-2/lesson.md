## From using tools to making them

You have already used `nc`, `nmap` and `grep`. In this room you write a small version of each one. The big ones are better, and you will keep using them. But the day you meet something strange, for which there is no tool, you will be able to make it.

Press **Start machine**. You work on the **attackbox**, with `nano` and `python3`.

## Talking to a service

A **socket** is one end of a connection, like the telephone in your hand. In Java it is `new Socket("target", 4000)`. In Python:

```
import socket

s = socket.create_connection(("target", 4000), timeout=5)
f = s.makefile("rw")          # use it like a file: read lines, write lines

print(f.readline())           # one line of what the service says
f.write("hello\n")            # what you say. "\n" is the Enter key
f.flush()                     # send it now!
```

Two details of the first line:

- `("target", 4000)` is a **pair**, machine and port. It is one single argument: that is why there are two brackets.
- `timeout=5` is an argument given by its name, which Java does not have. Here: wait five seconds at most.

Without `flush()`, Python waits to have more text before it sends anything. The service waits for you, you wait for the service, and nothing happens. If your program freezes, look there first.

## Fifty sums in ten seconds

Here is a program with the important part missing. Type `nano sums.py`, copy the program from here and paste it there:

```
import socket

s = socket.create_connection(("target", 4000), timeout=5)
f = s.makefile("rw")
print(f.readline())

for i in range(50):        # 50 times: from 0 to 49
    line = f.readline()
    # line is something like "412 + 88\n"
    total = ______________
    f.write(str(total) + "\n")
    f.flush()

print(f.readline())
```

You may use more than one line for the part that is missing.

[[sums]]

## Is that door open?

`nmap` without its extras is this function:

```
import socket

def is_open(host, port):
    s = socket.socket()
    s.settimeout(1)                          # wait for one second at most
    result = s.connect_ex((host, port))      # 0 if it could connect
    s.close()
    return result == 0
```

`def` starts a function, as `static boolean isOpen(String host, int port)` would in Java.

Python reads the file from top to bottom. So write the function first, and **below** it the lines that use it, with no spaces before them: what is indented belongs to the function.

[[ports]]

[[timeout]]

## Reading a page

```
import urllib.request

text = urllib.request.urlopen("http://target/visits.txt").read().decode()
for line in text.splitlines():
    print(line)
```

It is the `curl` of Python. What arrives from a website are bytes, and `decode()` turns them into text. `splitlines()` cuts that text into lines.

When you know how many pieces there are in each line, you can give each one a name:

```
ip, page, code = "10.20.0.7 /admin 403".split()
```

You met the code `403` in **How the Web Talks**: *you may not see this*. One or two are normal: somebody pressed the wrong link. A hundred from the same address mean that somebody is trying doors.

[[visitor]]

## What you can do now

You have written a client, a port scanner and a log analyser. Keep the three programs: the machine is deleted when you stop it, so copy them into your notebook.

Write your five lines too. Next comes **Hashes, Keys and Certificates**: how to know that nobody has read or changed a message.
