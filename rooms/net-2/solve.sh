cd "$(mktemp -d)"
timeout 10 tcpdump -n -i eth0 -A -l > cap 2>/dev/null
echo "who=$(grep -oE 'IP 10\.13\.37\.[0-9]+' cap | cut -d' ' -f2 | grep -v '\.10$' | sort | uniq -c | sort -nr | awk '{print $2}' | head -1)"
echo "syn=$(grep -oE 'Flags \[S\]' cap | head -1 | grep -o '\[S\]')"
echo "password=$(grep -oE 'password=[a-z0-9]+' cap | head -1 | cut -d= -f2)"
echo "closed=$(grep 'Flags \[R\.\]' cap | grep -oE '10\.13\.37\.10\.[0-9]+' | cut -d. -f5 | sort -u | head -1)"
echo "udp=$(grep -o 'FLAG{[0-9a-f]*}' cap | head -1)"
