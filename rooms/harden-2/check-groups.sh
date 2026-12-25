{ read -r _; read -r who; read -r group; } < /run/lab/case
in_group() { id -nG "$1" 2>/dev/null | tr ' ' '\n' | grep -q -x "$2"; }
id "$who" >/dev/null 2>&1 || { echo "$who has no account now, and works here. Only the group was too much."; exit 1; }
in_group build docker || { echo "build is not in docker any more, and it builds the website. Look at NOTES.txt."; exit 1; }
in_group ada adm || { echo "Ada cannot read the logs any more. Her group adm is right."; exit 1; }
for g in docker disk lxd sudo root shadow; do for p in vera nina leo tom mia; do in_group $p $g && { echo "$p is still in the group $g."; exit 1; }; done; done
for p in nina leo tom mia; do in_group $p workshop || { echo "$p has lost the group workshop, and needs it for the drawings."; exit 1; }; done
getent group "$group" >/dev/null || [ "$group" = lxd ] || { echo "The group $group has disappeared. Take out the person, not the group."; exit 1; }
echo "$who has the same as the others again. Nobody is root without a line in sudo that says so."
