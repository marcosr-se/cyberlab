# The name of the shop: always the one of the settings, in the emails and in the pages
U=http://localhost; home=$(grep -o '"home" *: *"[^"]*' /srv/site/settings.json | cut -d'"' -f4)
link() { curl -s -m 5 -o /dev/null "$@" -d user=leo $U/forgot; tail -1 /var/log/site/emails.log | grep -o 'http[^ ]*'; }
l=$(link); case $l in "$home"/new-password\?code=????*) ;; http://localhost/*) echo "Leo asks for a new password. The link has the name that came in his request, $l, and not the one of settings.json."; exit 1;; *) echo "Leo asks for a new password, and the link of his email is $l. It has to begin with $home/new-password?code="; exit 1;; esac
for h in "Host: far-away.example" "X-Forwarded-Host: far-away.example" "X-Forwarded-Host: 127.0.0.1:8088@far-away.example"; do
  l=$(link -H "$h"); case $l in "$home"/new-password\?code=????*) ;; *) echo "Somebody asks for the password of Leo, and writes in the request «$h». The email goes to Leo, and its link goes to $l"; exit 1;; esac
  p=$(curl -s -m 5 -H "$h" "$U/lamps?try=$RANDOM$RANDOM"); echo "$p" | grep -q 'far-away' && { echo "The emails are good. But in the page of the lamps the link still goes where «$h» says."; exit 1; }
  echo "$p" | grep -q "href=\"$home/\"" || { echo "In the page of the lamps, the link to log in has to go to $home/"; exit 1; }
done
echo "The shop knows its own name, and it does not ask anybody."
