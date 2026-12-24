ask() { echo "$1" | timeout 8 nc -N -w 5 target 7000; }
ask STATUS | grep -q "The horn is ready" || { echo "The horn does not answer STATUS from outside. The boats need that word: only TEST has to go."; exit 1; }
for w in TEST test " TEST "; do ask "$w" | grep -q "HOO" && { echo "HOOOONK! Somebody outside can still sound the horn. If you have already changed the settings, does the horn know?"; exit 1; }; done
echo "The horn answers the boats, and nobody can sound it."
