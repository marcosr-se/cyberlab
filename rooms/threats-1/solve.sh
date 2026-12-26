cd ~/threats
echo "door=$(grep ',small,' sector.csv | cut -d, -f4 | sort | uniq -c | sort -nr | head -1 | sed 's/^ *[0-9]* //')"
of() { grep -l "$1" messages/*.txt | sed 's/.*\///; s/\.txt//'; }
echo "honest=$(of 'You do not have to do anything')"
echo "money=$(of 'We$')"
note() { grep "$1" desk.txt | cut -d. -f1; }
echo "families=$(note 'every program')$(note 'by itself')$(note 'free program')$(note 'lies about')$(note 'random bytes')"
echo "quiet=$(note 'list of contacts')$(note 'letter by letter')$(note toolbar)$(note 'colleague left')"
echo "tricks=$(of '^A text message')$(of '^A telephone call')$(of '^A sticker')$(of 'Fourteen times')$(of 'USB stick')"
echo "motive=GBDEFC"
echo "voice=DEACB"
step() { grep "$1" glow.txt | cut -d. -f1; }
echo "chain=$(step 'who pays')$(step 'prepare')$(step 'arrives')$(step 'says yes')$(step 'copies itself')$(step 'Every five')$(step 'takes a copy')"
echo "break=6"
cut -d, -f2 indicators.csv | tail -n +2 > ~/values.txt
echo "victim=$(grep -F -w -f ~/values.txt dns.log | grep -v cdn | cut -d' ' -f2 | sort -u)"
echo "fresh=$(grep -E 'invoice-[0-9]+' dns.log | grep -v -F -w -f ~/values.txt | cut -d' ' -f3 | sort -u)"
echo "corner=infrastructure"
echo "label=TLP:CLEAR"
