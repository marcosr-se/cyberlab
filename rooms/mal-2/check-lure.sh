cd /home/student/document || exit 1
s=/home/student/document/lure.yar
[ -f $s ] || { echo "I cannot find ~/document/lure.yar."; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; mkdir "$T/bad" "$T/good"
# New macros, all of them text and all of them cut: brothers of the family, and honest ones that have only two of the three things
python3 - "$T" <<'P'
import sys
T = sys.argv[1]; start = ["autoopen", "Document_Open", "AUTOCLOSE", "document_Close"]
def put(name, first, *lines): open(f"{T}/{name}.txt", "w").write(f"VBA MACRO ThisDocument.cls\nin file: word/vbaProject.bin - OLE stream: 'VBA/ThisDocument'\nPrivate Sub {first}()\n" + "".join(f"    {x}\n" for x in lines) + "End Sub\n")
hide = ['zo = STRREVERSE("ex" & "e.x")', "For Each pu In Array(110, 111, 112)", "ka = ka & chr(pu - 4)", "Next"]
run = ["Shell (cut)", 'createobject("wscript.shell").(cut)']
for i, w in enumerate(start): put(f"bad/{i}", w, *hide, run[i % 2])
for i, w in enumerate(start):
    put(f"good/run{i}", w, "path = Chr(34) & \"C:\\Lamps\\lamps.exe\" & Chr(34)", run[i % 2])
    put(f"good/hide{i}", w, *hide, "MsgBox zo")
put("good/button1", "PrintAll", *hide, run[0]); put("good/button2", "SendAll", *hide, run[1]); put("good/plain", "CountLamps", "MsgBox 40")
P
chmod -R a+rX "$T"
run() { setpriv --reuid student --regid student --init-groups timeout 20 yara $s "$1"; }
o=$(run "$T/bad" 2>&1); grep -q "error" <<< "$o" && { echo "YARA does not understand the rule:"; grep error <<< "$o" | head -3; exit 1; }
f=$(run family 2>/dev/null)
for x in ours brother-1 brother-2; do grep -q "family/$x.txt" <<< "$f" || { echo "It does not find family/$x.txt. VBA does not care about capital letters, and YARA does, until you tell it."; exit 1; }; done
c=$(run clean 2>/dev/null); [ -z "$c" ] || { echo "It shouts about a macro of a colleague: $(head -1 <<< "$c" | sed 's/.*clean/clean/'). Which of the three things does it have, and which one not?"; exit 1; }
for i in 0 1 2 3; do grep -q "bad/$i.txt" <<< "$o" || { echo "I have made four new brothers, one for each word that starts a macro of Word in the lesson, with other names and other numbers. Your rule misses at least one."; exit 1; }; done
c=$(run "$T/good" 2>/dev/null)
grep -q good/run <<< "$c" && { echo "It marks a new honest macro that starts by itself and opens a program, and hides nothing. (Chr(34) is only a quotation mark.)"; exit 1; }
grep -q good/hide <<< "$c" && { echo "It marks a new honest macro that starts by itself and turns a text round, and never opens a program."; exit 1; }
[ -z "$c" ] || { echo "It marks a new honest macro that waits until somebody presses a button."; exit 1; }
echo "It finds the family, also four new brothers, and it is quiet with the macros of your colleagues."
