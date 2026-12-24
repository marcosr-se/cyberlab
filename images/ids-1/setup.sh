#!/bin/bash
# gen.py invents the case and prints its answers. Nothing in it is real.
set -e
A=$(mktemp)
python3 /lab/gen.py /root/ids > "$A"
lab-answer scout "$(sed -n 's/^scout=//p' "$A")"
rm -f "$A" /lab/gen.py; rm -rf /lab/__pycache__
ssh-keygen -A >/dev/null
