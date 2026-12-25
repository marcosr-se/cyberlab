#!/bin/bash
ss -Hltn | grep -q ":22 " && pgrep -x cron > /dev/null && nft list table inet wall > /dev/null
