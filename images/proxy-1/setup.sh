#!/bin/bash
set -e
f=/srv/site/site.properties
{
  echo "price=$(lab-flag price)"
  echo "seats=$(lab-flag seats)"
  echo "agent=$(lab-flag agent)"
  echo "seat=$(lab-flag seat)"
} > $f
chown root:www $f; chmod 640 $f
