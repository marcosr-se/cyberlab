#!/bin/bash
set -e
D=/srv/site
# The awk of Debian repeats the same case with a seed of 2^31 or more, so the seed is always smaller.
# Five vouchers for Mia, and the ones that the shop has sold on paper
awk -v seed="$((RANDOM * 32768 + RANDOM))" 'BEGIN {
  srand(seed); letters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
  while (n < 1500) {
    code = "GIFT-"; for (i = 0; i < 8; i++) code = code substr(letters, 1 + int(rand() * 32), 1)
    if (!(code in seen)) { seen[code]; n++; print code ";20;" (n <= 5 ? "mia" : "-") }
  }
}' > $D/vouchers.csv
{ echo "station = $(lab-flag negative)"; echo "bank = $(lab-flag twice)"; } > $D/secrets.properties
chown root:www $D/vouchers.csv $D/secrets.properties; chmod 640 $D/vouchers.csv $D/secrets.properties

# Last night: people who use their vouchers, people who press the button twice, and one who does it on purpose.
install -d -o www -g www /var/log/site
install -o www -g www -m 644 /dev/null /var/log/site/vouchers.log
who=($(shuf -e leo sara tom nina omar ada ivan marta bruno carla diego elena))
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v who="${who[*]}" '
  function r(n) { return int(rand() * n) }
  function clock(t) { return sprintf("2027-01-14T%02d:%02d:%02dZ", 18 + int(t / 3600), int(t / 60) % 60, t % 60) }
  function code(  c, i) { c = "GIFT-"; for (i = 0; i < 8; i++) c = c substr("ABCDEFGHJKLMNPQRSTUVWXYZ23456789", 1 + r(32), 1); return c }
  function line(t, user, c, result) { print clock(t), user, c, result }
  BEGIN {
    srand(seed); split(who, w, " "); thief = w[1]; accident = w[2]; school = w[3]; nervous = w[4]
    for (i = 4; i <= 12; i++) for (k = 1 + r(3); k > 0; k--) {        # normal use. Some of them try it again later
      t = r(20000); c = code(); line(t, w[i], c, "accepted")
      if (r(2)) line(t + 5 + r(60), w[i], c, "refused")
    }
    t = r(15000); for (k = 14 + r(5); k > 0; k--) line(t += 6 + r(20), school, code(), "accepted")
    t = r(20000); c = code(); line(t, nervous, c, "accepted"); for (k = 11 + r(6); k > 0; k--) line(t += 1 + r(4), nervous, c, "refused")
    t = r(20000); c = code(); line(t, accident, c, "accepted"); line(t, accident, c, "accepted")
    for (k = r(3); k > 0; k--) line(t += 600, accident, code(), "accepted")
    t = 3000 + r(9000); extra = 0
    c = code(); line(t, thief, c, "accepted"); line(t += 15, thief, c, "refused")
    for (k = 4 + r(3); k > 0; k--) {
      c = code(); t += 25 + r(60); n = 2 + r(3); extra += n - 1
      for (j = 0; j < n; j++) line(t, thief, c, "accepted")
      if (r(2)) line(t + 1, thief, c, "refused")
    }
    print "loss=" extra * 20 > "/dev/stderr"
  }' 2> $D/loss | sort > /var/log/site/vouchers-last-night.log
chmod 644 /var/log/site/vouchers-last-night.log
lab-answer thief "${who[0]}"
lab-answer loss "$(sed -n 's/loss=//p' $D/loss)"
rm $D/loss
