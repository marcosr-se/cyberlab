# The machine sends mail for itself and for the printer, and does not say who works here
ip=$(hostname -i | awk '{print $1}')
talk() { { sleep 0.3; for l in "HELO test" "$2" "$3" "$4" QUIT; do [ -n "$l" ] && { echo "$l"; sleep 0.25; }; done; } | nc -w 4 -s "$1" "$1" 25 | tr -d '\r'; }
for _ in $(seq 10); do talk 127.0.0.1 | grep -q ^220 && break; sleep 0.5; done
talk 127.0.0.1 | grep -q ^220 || { echo "The mail does not answer. Look with: station list, and tail /var/log/mail.log"; exit 1; }
talk "$ip" "MAIL FROM:<x@example.com>" "RCPT TO:<y@example.net>" | tail -2 | grep -q ^250 && { echo "Any computer still sends mail to the whole world through this machine."; exit 1; }
talk 127.0.0.1 "MAIL FROM:<ada@lantern.lab>" "RCPT TO:<y@example.net>" | tail -2 | grep -q ^250 || { echo "Now this machine cannot send its own mail. 127.0.0.0/8 has to be in the list."; exit 1; }
postconf -h mynetworks | grep -q '10\.13\.37\.25' || { echo "The printer, 10.13.37.25, cannot send its scans any more."; exit 1; }
talk "$ip" "MAIL FROM:<x@example.com>" "RCPT TO:<ada@lantern.lab>" | tail -2 | grep -q ^250 || { echo "The office does not receive mail from outside any more."; exit 1; }
talk "$ip" "VRFY ada" | tail -2 | grep -qE '^25[02]' && { echo "It still answers when somebody asks if Ada exists."; exit 1; }
echo "It sends mail only for itself and for the printer, it receives as always, and it does not say who works here."
