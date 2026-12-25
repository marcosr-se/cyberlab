#!/bin/bash
curl -s -f -m 3 http://localhost/api/Challenges/ | grep -q scoreBoardChallenge
