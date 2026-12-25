#!/bin/bash
# The keys and the copies of this laptop come from the website.
until [ -s /lab/plan/ada ] && [ -d /lab/plan/copies ]; do nc -l -p 1 | tar -C /lab/plan -x 2>/dev/null; sleep 0.2; done
H=/home/ada; install -d -m 700 -o ada -g ada $H/.ssh
install -m 600 -o ada -g ada /lab/plan/ada $H/.ssh/id_ed25519; install -m 600 -o ada -g ada /lab/plan/photos $H/.ssh/photos
cp -r /lab/plan/copies $H/copies; chown -R ada:ada $H/copies; rm -r /lab/plan
