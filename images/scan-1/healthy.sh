#!/bin/bash
ss -Hltn | grep -q ':22 ' && curl -s -m 2 http://127.0.0.1/ | grep -q lamps
