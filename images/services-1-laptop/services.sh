#!/bin/bash
# The papers of this laptop come from the other machine. Then Tom sends one photo after another.
until [ -s /lab/plan/tom.txt ]; do nc -l -p 1 | tar -C /lab/plan -x 2>/dev/null; sleep 0.2; done
install -m 600 -o nina -g nina /lab/plan/nina.txt /home/nina/nina.txt
install -d -m 700 -o tom -g tom /home/tom/.ssh; install -m 600 -o tom -g tom /lab/plan/id_ed25519 /home/tom/.ssh/id_ed25519
install -m 600 -o tom -g tom /lab/plan/tom.txt /home/tom/password.txt; rm -r /lab/plan; touch /lab/told
exec runuser -u tom -- send-photos
