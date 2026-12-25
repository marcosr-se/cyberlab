# From the laptop of Ada: who can still use the website as a bridge, and to where
s() { ssh -n -o BatchMode=yes "$@" 2>/dev/null; }
photos="-i $HOME/.ssh/photos -o IdentitiesOnly=yes photos@target"
ask() { (printf 'GET / HTTP/1.0\r\n\r\n'; sleep 1) | timeout 6 ssh -o BatchMode=yes -W "$@" 2>/dev/null; }
s ada@target true || { echo "Ada cannot come into the website by SSH any more. Look at it with: sshd -t"; exit 1; }
s $photos true || { echo "The company of the photos cannot come in any more, and they have to leave their files."; exit 1; }
ask office:22 $photos | grep -q SSH && { echo "The company of the photos can still make a tunnel to the office."; exit 1; }
timeout 6 ssh -n -o BatchMode=yes -o ExitOnForwardFailure=yes -R 9797:localhost:22 $photos true 2>/dev/null && { echo "The company of the photos can still open a door on the website that comes out at their house (-R)."; exit 1; }
[ "$(s -J ada@target ada@office hostname)" = office ] || { echo "Ada cannot get to the office through the bridge any more."; exit 1; }
ask office:80 ada@target | grep -q panel && { echo "Ada can still go to any port of the office. She only needs 22: PermitOpen."; exit 1; }
ask office:5432 ada@target | grep -q 37 && { echo "Ada can still go to port 5432 of the office. She only needs 22: PermitOpen."; exit 1; }
echo "Only Ada crosses, and only to port 22 of the office."
