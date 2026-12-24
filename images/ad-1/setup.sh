#!/bin/bash
# gen.py invents the case and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/office > "$A"
while IFS='=' read -r name value; do lab-answer "$name" "$value"; done < "$A"
rm -f "$A" /lab/gen.py
chown -R student:student $H
