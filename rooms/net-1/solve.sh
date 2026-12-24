echo "my-ip=$(ip -br addr show eth0 | grep -oE '[0-9.]+/' | head -1 | tr -d /)"
echo "target-ip=$(getent hosts target | cut -d' ' -f1)"
echo "talk=$(printf 'HELLO\n' | timeout 5 nc -N target 5000 | grep -o 'FLAG{.*}')"
echo "ports=$(nmap target </dev/null | grep -c open)"
echo "version=$(timeout 3 nc target 22 </dev/null | grep -o OpenSSH)"
port=$(nmap -p- target </dev/null | grep open | cut -d/ -f1 | sort -n | tail -1)
echo "hidden-port=$port"
echo "hidden=$(timeout 3 nc target "$port" </dev/null | grep FLAG)"
