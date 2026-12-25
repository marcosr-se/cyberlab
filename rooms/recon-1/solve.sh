P=$(nmap -p- target </dev/null | grep ' open ' | cut -d/ -f1)
echo "ports=$(echo "$P" | wc -l | tr -d ' ')"
echo "version=$(timeout 3 nc target "$(echo "$P" | sort -n | tail -1)" </dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+')"
echo "why=b"; echo "trace=c"
echo "back=5432"
