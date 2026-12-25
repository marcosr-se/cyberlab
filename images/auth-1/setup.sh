#!/bin/bash
set -e
install -d -o www -g www /var/log/site
install -o www -g www -m 644 /dev/null /var/log/site/emails.log     # empty until somebody asks for a new password
# Last night's sessions. Some people change of address (from the wifi of home to the telephone), and some press "back" after they leave.
names=($(shuf -e ada iker omar nina ruth paul jon eva max sofia luis ines hugo carla dario noa alba bruno))
last=($(seq 2 250 | shuf -n 40))
net=($(shuf -e 203.0.113 198.51.100 192.0.2))
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v who="${names[*]}" -v pool="${last[*]}" -v nets="${net[*]}" '
  function r(n) { return int(rand() * n) }
  function hex(k,  s) { s = ""; while (k-- > 0) s = s substr("0123456789abcdef", 1 + r(16), 1); return s }
  function clock(t,  h) { h = 18 + int(t / 3600); return sprintf("2027-03-%02dT%02d:%02d:%02dZ", h < 24 ? 9 : 10, h % 24, int(t / 60) % 60, t % 60) }
  function line(s, t, ip, user, page) { print s, clock(t), ip, user, page }
  function ip() { return net[1 + r(3)] "." n[++used] }
  BEGIN {
    srand(seed); k = split(who, name, " "); split(pool, n, " "); split(nets, net, " "); split("/account /orders /address /cards", page, " ")
    for (i = 1; i <= k; i++) {
      s = hex(8); a = ip(); t = 60 + r(27000); line(s, t, a, name[i], "/login")
      for (j = 0; j < 2 + r(3); j++) line(s, t += 15 + r(90), a, name[i], page[1 + r(4)])
      if (i % 4 == 2) { a = ip(); for (j = 0; j < 2; j++) line(s, t += 200 + r(200), a, name[i], page[1 + r(4)]) }   # the telephone
      if (i % 3 != 0 || i == 1) line(s, t += 20 + r(60), a, name[i], "/logout")
      if (i == 4 || i == 8) line(s, t += 4 + r(6), a, name[i], "/account")                                              # the button "back"
      if (i == 1) { b = ip(); line(s, t += 500 + r(900), b, name[i], "/account"); line(s, t += 20, b, name[i], "/cards"); line(s, t += 30, b, name[i], "/address") }
    }
  }' | sort -k2,2 > /var/log/site/sessions.log
chmod 644 /var/log/site/sessions.log
lab-answer victim "${names[0]}"
