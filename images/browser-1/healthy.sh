#!/bin/bash
curl -s -f -m 3 -o /dev/null http://localhost/ && chat https://lantern.example points | grep -q "you have"
