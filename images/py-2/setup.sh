#!/bin/bash
set -e
cd /srv/site
lab-flag sums > sums.flag
shuf -i 6000-6200 -n 3 | sort -n > ports.txt
lab-answer ports "$(paste -sd' ' ports.txt)"
# 3000 visits. Many come from busy addresses, but only one address collects refusals.
ips=(); for i in $(shuf -i 2-250 -n 12); do ips+=("10.20.0.$i"); done
bad=${ips[0]}
{
  for _ in $(seq 2600); do echo "${ips[$((RANDOM % 11 + 1))]} /page/$((RANDOM % 90)) 200"; done
  for _ in $(seq 240); do echo "${ips[$((RANDOM % 11 + 1))]} /page/$((RANDOM % 900 + 100)) 404"; done
  for _ in $(seq 60); do echo "${ips[$((RANDOM % 11 + 1))]} /admin 403"; done
  for _ in $(seq 100); do echo "$bad /admin/$((RANDOM % 900)) 403"; done
} | shuf > visits.txt
lab-answer visitor "$bad"
chown root:www ./*; chmod 640 ./*
