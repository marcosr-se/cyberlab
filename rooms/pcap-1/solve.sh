cd ~/capture
t() { tshark -r capture.pcap "$@" 2>/dev/null; }
l=$(t -Y http.request -T fields -e ip.src -e http.host -e http.request.uri | grep '\.exe'); v=$(cut -f1 <<< "$l")
echo "file=$(cut -f3 <<< "$l" | tr -d /)"; echo "victim=$v"
tshark -r capture.pcap -q --export-objects "http,$HOME/out" >&2
echo "hash=$(sha256sum ~/out/*.exe | cut -d' ' -f1)"
s=$(t -Y "tcp.flags.syn==1 && tcp.flags.ack==0 && ip.src==$v" -T fields -e ip.dst | sort | uniq -c | sort -n | tail -1 | awk '{print $2}'); echo "scanned=$s"
p=$(t -Y "tcp.flags.syn==1 && tcp.flags.ack==1 && ip.src==$s" -T fields -e tcp.srcport | sort -u); echo "open=$p"
# The same command as in the lesson: requests and answers one after the other, and the good password just before the 200.
echo "password=$(t -d "tcp.port==$p,http" -Y "tcp.port==$p && http" -T fields -e http.authbasic -e http.response.code | awk -F'\t' '$1 {w = $1} $2 == 200 {print w}' | cut -d: -f2)"
d=$(t -Y "dns.flags.response==0 && ip.src==$v" -T fields -e dns.qry.name | awk -F. 'length($1) > 20 {print $(NF-1)"."$NF}' | sort -u); echo "domain=$d"
echo "secret=$(t -Y "dns.flags.response==0 && dns.qry.name contains \"$d\"" -T fields -e dns.qry.name | cut -d. -f1 | xxd -r -p | grep -oE 'FLAG\{[^}]*\}')"
echo "older=pc-22"
