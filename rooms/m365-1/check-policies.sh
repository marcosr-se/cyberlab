export OFFICE=/home/student/office
r=$(whatif --plain 2>&1) || { echo "$r"; exit 1; }
want=(x STEP STEP STEP OUT OUT IN OUT OUT OUT STEP OUT OUT IN IN STEP)
why=(x "She has to be able to work, and to give the second step." "He has to be able to work, and to give the second step." "A good person on a trip comes in, with the second step."
 "A password alone is not enough." "The panel of the shop is a program too, and the first policy has to speak of every program."
 "The printer has no telephone, and it is in its place. It has to come in." "The printer is not a person who travels. From outside, no."
 "The old programs cannot give a second step, so they do not come in." "There are two kinds of old program. ActiveSync is the other one."
 "She has the two things, so she comes in, after the second step." "The second step is not enough for an administrator: it has to be a computer of ours too."
 "A code can be stolen. The computer of the company cannot be sent by email." "That day it is the only way back. No policy may stop it." "That day it is the only way back. No policy may stop it." "They work here: they come in, with the second step.")
say() { case $1 in OUT) echo "does not come in";; STEP) echo "comes in, after the second step";; IN) echo "comes in with the password alone";; esac; }
while IFS='|' read -r n got what; do
  if [[ $n =~ ^[0-9]+$ ]]; then
    [ "$got" = "${want[$n]}" ] || { echo "Situation $n, $what: $(say "$got"). ${why[$n]}"; exit 1; }
  elif [ "$got" != OUT ]; then echo "I have tried $what, and it $(say "$got"). Is that name written in a place where it should not be?"; exit 1; fi
done <<< "$r"
[ "$(grep -c . <<< "$r")" -gt 60 ] || { echo "Something is missing in the folder office. Press Reset, and begin again."; exit 1; }
echo "The fifteen are right, and nobody comes in with only a stolen password."
