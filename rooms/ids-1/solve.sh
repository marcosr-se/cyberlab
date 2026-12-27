cd ~/ids
ids-try example.rules morning.pcap >&2
echo "scout=$(ids-try example.rules morning.pcap | grep -oE '[0-9.]+:[0-9]+ ->' | head -1 | cut -d: -f1)"
echo "default=drop"; echo "ips=IPS"
# These are worked out from the lesson, not from the machine.
echo "guards=HPNBE"
