# The line is cut, and it stays cut
# Their visits to the website, at port 80, are letters: those can go on
open() { ss -Htn state established dst 10.13.37.66 | awk '$3 !~ /:80$/' | grep -q .; }
open && { echo "The conversation is still open. Look again with ss -tnp."; exit 1; }
sleep 10
open && { echo "You had cut the line, and a few seconds later it is open again: they have come back."; exit 1; }
echo "I have waited for ten seconds, and nobody has come back."
