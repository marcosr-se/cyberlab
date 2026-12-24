#!/bin/bash
set -e
f=/srv/site/site.properties
{
  echo "header=$(lab-flag header)"
  echo "comment=$(lab-flag comment)"
  echo "query=$(lab-flag query)"
  echo "post=$(lab-flag post)"
  echo "cookie=$(lab-flag cookie)"
  echo "redirect=$(lab-flag redirect)"
} > $f
day=$(shuf -n1 -e monday tuesday wednesday thursday friday saturday sunday)
word=$(shuf -n1 -e umbrella thunder compass lighthouse blizzard)
echo "day=$day" >> $f
echo "word=$word" >> $f
chown root:www $f; chmod 640 $f
