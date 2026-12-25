#!/bin/bash
# Ready when it answers here, and the other two machines have their papers.
curl -s -m 3 http://localhost/ | grep -q Lamps || curl -s -m 3 http://localhost/ | grep -q "office does not answer" || exit 1
ss -Hltn | grep -q ":22 "
