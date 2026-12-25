cd ~/bytes
t() { tshark -r office.pcap "$@" 2>/dev/null; }
h=$(tcpdump -n -r one.pcap -x 2>/dev/null | grep '0x0000' | awk '{print $6}' | cut -c1-2); l=$((0x$h))
if [ $l -le 64 ]; then echo "hops=$((64 - l))"; else echo "hops=$((128 - l))"; fi
f=$(t -Y tcp -T fields -e tcp.flags | sort -u | grep -vE '0x0*(2|4|10|11|12|14|18)$' | grep -oE '...$')
s=$(t -Y "tcp.flags==0x$f" -T fields -e ip.src | sort -u); echo "scan=$s"
echo "open=$(t -q -z "conv,tcp,ip.addr==$s" | awk '/<->/ && $4 == 0 {print $3}' | cut -d: -f2)"
c=$(t -Y 'ip.flags.mf==1' -T fields -e ip.src | grep -v '^10\.' | sort -u)
echo "page=$(t -Y "http.request && ip.src==$c" -T fields -e http.request.uri)"
w=$(t -Y 'icmp.type==8' -T fields -e ip.src -e ip.len | awk '$2 != 84 && $2 < 1000 {print $1}' | sort -u)
echo "secret=$(t -Y "icmp.type==8 && ip.src==$w" -T fields -e data.data | xxd -r -p | grep -oE 'FLAG\{[^}]*\}')"
d=$(t -Y 'tls.handshake.type==1 && !tls.handshake.extensions_server_name' -T fields -e ip.dst | sort -u)
echo "cert=$(t -Y "tls.handshake.type==11 && ip.src==$d" -T fields -e x509ce.dNSName | sort -u)"
b=$(t -q -z conv,udp | grep '<->' | head -1 | awk '{print $3}' | cut -d: -f1)
echo "quic=$(t -Y "ip.dst==$b && tls.handshake.type==1" -T fields -e tls.handshake.extensions_server_name | sort -u)"
