cd ~
echo "owner=$(ls -l /srv/station/plan.txt | tr -s ' ' | cut -d' ' -f3)"
echo "octal=640"
echo "group=$(grep -o 'FLAG{.*}' /srv/station/night.txt)"
[ -r /srv/station/day.txt ] && echo "day.txt must not be readable" >&2
./unlock.sh 2>/dev/null && echo "unlock.sh must not run before chmod" >&2
chmod u+x unlock.sh
echo "execute=$(./unlock.sh)"
sudo -n -l | grep -q shift-report || echo "sudo -l does not show the rule" >&2
echo "sudo=$(sudo -n /usr/bin/cat /root/shift-report.txt | grep FLAG)"
echo "process=$(ps aux | grep beacon | grep -o 'FLAG{[0-9a-f]*}' | head -1)"
# These are worked out from the lesson, not from the machine.
echo "heavy=871 shop"
