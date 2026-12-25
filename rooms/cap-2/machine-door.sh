# From web: the shop still finds the door of files
for _ in 1 2 3 4; do timeout 2 bash -c "</dev/tcp/10.13.37.10/22" 2>/dev/null && exit 0; sleep 1; done
echo "The machine web cannot knock at port 22 of files any more. The chain for what comes in was right: leave it as it was."; exit 1
