cd ~/job
# the invoice that opened just before the note about a real customer
echo "stranger=$(grep -h 'invoice?id=[0-9]' notes/* | grep -o 'id=[0-9]*' | cut -d= -f2 | while read -r n; do grep -h -A 1 "id=$n\"" notes/* | grep -q '@' && echo "$n"; done | sort -u)"
echo "readers=VBVB"
echo "proved=ACD"
echo "title=b"
echo "vector=NLPLN"
# These are worked out from the lesson, not from the machine.
echo "triage=N2P13"
