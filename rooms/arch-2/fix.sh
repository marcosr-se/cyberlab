cd /home/student/net
while IFS=, read -r sw port mode vlan d; do
  k=$(grep "^$d," devices.csv | cut -d, -f2)
  case $k in office) v=10;; server) v=20;; shop) v=30;; camera) v=40;; visitors) v=50;; *) v=;; esac
  [ -n "$v" ] && { mode=access; vlan=$v; }
  [ "$d" = nothing ] && { mode=off; vlan=-; }
  case $d in sw-1|sw-2) vlan="10 40 50";; esac
  echo "$sw,$port,$mode,$vlan,$d"
done < ports.csv > .x; cat .x > ports.csv; rm -f .x
one=$(grep ' proposals' theirs.conf | sed 's/.*, //'); two=$(grep 'esp_proposals' theirs.conf | sed 's/.*, //'); n=$(grep 'local_ts' theirs.conf | sed 's/.*= //')
sed -e "s|^\( *proposals = \).*|\1$one|" -e "s|\(esp_proposals = \).*|\1$two|" -e "s|\(remote_ts = \).*|\1$n|" ours.conf > .x; cat .x > ours.conf; rm -f .x
