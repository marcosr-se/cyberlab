page=$(curl -s -m 5 http://localhost/)
[ -n "$page" ] || { echo "The website of Quaypay does not answer. Press Reset."; exit 1; }
# the new keys were made "today": they are the ones that must work
old=$(echo "$page" | grep '<td>shop</td>' | grep -v '<td>today</td>')
echo "$old" | grep -q '<td>active</td>' && { echo "The old key of the shop still works, for you and for anybody who has copied it."; exit 1; }
echo "$page" | grep '<td>shop</td>' | grep -q '<td>active</td>' || { echo "The shop has no key that works, so it cannot charge anybody."; exit 1; }
echo "The old key opens nothing now, and the shop has a new one."
