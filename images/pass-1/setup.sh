#!/bin/bash
set -e
H=/home/student/leak
install -d -o student -g student $H
found=$(python3 /lab/gen.py $H)
read -r twins danger staff tester <<< "$found"
lab-answer twins "$twins"
lab-answer danger "$danger"
lab-answer staff "$staff"
lab-answer tester "$tester"
cp /lab/speed.py $H/
chown -R student:student $H; chmod 644 $H/*
# The shop still works with the same file that got out.
cp $H/users.txt /srv/site/users.txt
chown www:www /srv/site/users.txt; chmod 600 /srv/site/users.txt
