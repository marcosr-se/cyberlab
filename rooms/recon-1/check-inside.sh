# From inside: the old shop still finds its data
curl -s -m 5 http://localhost/ | grep -q 'still have: [0-9]' || { echo "The old shop opens, but it does not find its data any more: look at the page. The data has to go on, only for this machine."; exit 1; }
echo "The old shop still knows how many lamps there are."
