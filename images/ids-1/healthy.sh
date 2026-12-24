#!/bin/bash
for p in 80 9000 5432 22; do timeout 2 bash -c "</dev/tcp/localhost/$p" || exit 1; done
