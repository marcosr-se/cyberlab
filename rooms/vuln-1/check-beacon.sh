ask() { echo "$1" | timeout 8 nc -N -w 5 target 5000; }
ask LIGHT | grep -q "The light is on" || { echo "The beacon does not answer from outside, and the boats are outside."; exit 1; }
ask LIGHT | grep -q "BEACON 2.2" || { echo "From outside, the beacon still says that it is the old version."; exit 1; }
for w in DEBUG debug " DEBUG "; do ask "$w" | grep -qE "key=|seconds=|station=" && { echo "From outside, the word DEBUG still shows the settings."; exit 1; }; done
echo "Version 2.2, seen from outside. The station has kept its settings, and DEBUG tells nothing."
