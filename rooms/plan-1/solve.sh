cd ~/plan
echo "ghost=$(grep ',no,' people.csv | cut -d, -f1)"
last=0; best=0; tail -n +2 simulation.csv | { while IFS=, read -r l h _; do m=$((10#${h%:*} * 60 + 10#${h#*:})); [ $last -gt 0 ] && [ $((m - last)) -gt $best ] && best=$((m - last)) && who=$l; last=$m; done; echo "slow=$who"; }
echo "release=$(grep -v ',no' machines.csv | tail -n +2 | cut -d, -f1)"
echo "declare=NTNS"
echo "tell=CADB"
echo "practice=BDAC"
echo "root=SCRC"
echo "after=EAAE"
