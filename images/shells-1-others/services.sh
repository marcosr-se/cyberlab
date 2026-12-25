#!/bin/bash
exec java -Xmx32m -XX:TieredStopAtLevel=1 -Djava.net.preferIPv4Stack=true -cp /lab Others "$(hostname)"
