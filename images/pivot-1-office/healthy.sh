#!/bin/bash
[ -s /home/ada/report.csv ] && [ ! -d /lab/plan ] && curl -s -m 2 http://localhost:5432/ | grep -q 37 && ss -Hltn | grep -q ":22 "
