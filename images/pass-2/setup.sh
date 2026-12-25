#!/bin/bash
set -e
install -d -o www -g www /var/log/site
# Last night at the door: an old tablet that does not know the new password, an office where everybody goes out by the same
# address, somebody who tries many passwords with one name, and somebody who tries one password with many names.
names=($(shuf -e ada iker omar nina ruth paul jon eva max sofia luis ines hugo carla dario noa alba bruno teo vera olga marc lola ivan gala rita saul elsa nico pablo lena igor aina quim dani))
last=($(seq 2 250 | shuf -n 40))
net=($(shuf -e 203.0.113 198.51.100 192.0.2))
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v who="${names[*]}" -v pool="${last[*]}" -v nets="${net[*]}" '
  function r(n) { return int(rand() * n) }
  function clock(t,  h) { h = 18 + int(t / 3600); return sprintf("2027-04-%02dT%02d:%02d:%02dZ", h < 24 ? 6 : 7, h % 24, int(t / 60) % 60, t % 60) }
  function line(t, ip, user, how) { print clock(t), ip, user, how }
  BEGIN {
    srand(seed); k = split(who, name, " "); split(pool, n, " "); split(nets, net, " ")
    for (i = 8; i <= k; i++) { ip = net[1 + r(3)] "." n[i]; t = r(30000); if (r(4) == 0) line(t, ip, name[i], "no"); line(t + 12, ip, name[i], "yes") }
    office = net[1] "." n[1]; for (i = 9; i <= 22; i++) line(300 + r(3000), office, name[i], "yes")
    tablet = net[2] "." n[2]; for (t = 200 + r(300); t < 30000; t += 600) line(t, tablet, "leo", "no")
    many = net[3] "." n[3]; t = 5000 + r(3000); for (i = 0; i < 55; i++) line(t += 1 + r(3), many, "mia", "no")
    one = net[1 + r(3)] "." n[4]; t = 14000 + r(6000); at = 12 + r(18)
    for (i = 1; i <= k; i++) line(t += 40 + r(50), one, name[i], i == at ? "yes" : "no")
    print name[at] > "/dev/stderr"
  }' 2> /tmp/fell | sort -s -k1,1 > /var/log/site/door.log
chmod 644 /var/log/site/door.log
lab-answer fell "$(cat /tmp/fell)"; rm -f /tmp/fell
