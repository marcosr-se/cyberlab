#!/bin/bash
set -e
pw=$(shuf -n1 -e sunrise harbour lantern pepper marble)$(shuf -i 100-999 -n1)
closed=$(shuf -i 9100-9199 -n1)
lab-answer password "$pw"
lab-answer closed "$closed"
{ echo "pw=$pw"; echo "closed=$closed"; echo "note='$(lab-flag udp)'"; } > /run/lab/office
