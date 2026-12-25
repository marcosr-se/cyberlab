#!/bin/bash
curl -s -m 3 http://127.0.0.1:9090/ | grep -q "Panel of the warehouse" && curl -s -m 3 http://127.0.0.1/ | grep -q "warehouse"
