#!/bin/bash
# gen.py invents the notes of the test and prints the answer. Nothing in them is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/job > "$A"
lab-answer stranger "$(sed -n 's/^stranger=//p' "$A")"
# What the button of the report has to look for. The student does not see it.
mv $H/job/.case.json /run/lab/case.json
cp /lab/report.md /lab/page.txt $H/job/
rm -f "$A" /lab/gen.py
chown -R student:student $H
