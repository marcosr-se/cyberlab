#!/bin/bash
curl -s -f -m 5 http://localhost/old | grep -q "Opening hours"
