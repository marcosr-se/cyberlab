read -r svc _ < /run/lab/names
id "$svc" >/dev/null 2>&1 || { echo "The account $svc does not exist any more, and a program of the company needs it."; exit 1; }
[ "$(passwd -S "$svc" | cut -d' ' -f2)" = L ] || { echo "The password of $svc still works."; exit 1; }
echo "They can no longer get in through that door."
