cd /var/log/foundry
echo "came=$(grep 'Accepted password' ssh.log | sed 's/.* from //')"
p=$(grep -E ' root [^ ]+ -> sh$' programs.log | head -1 | cut -d' ' -f4)
case $p in seek) w=/usr/local/bin/seek ;; night.sh) w=/opt/foundry/night.sh ;; *) w=/srv/tools/$p ;; esac; echo "way=$w"
echo "call=$(sort -k5 -n calls.log | tail -1 | awk '{print $3 ":" $4}')"
echo "back=$(grep -E ' root sh -> (tee|cp) ' programs.log | sed 's/.* //')"
