#!/bin/bash
ss -Hltn | grep -q ':5000 ' && ss -Hltn | grep -q ':7000 '
