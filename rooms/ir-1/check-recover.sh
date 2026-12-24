grep -q "\.example" /srv/site/App.java && { echo "The file of the website still has the line that they added."; exit 1; }
for _ in 1 2 3 4 5 6; do p=$(curl -s -m 4 http://localhost/pay) && break; sleep 1; done
grep -q "Card number" <<< "$p" || { echo "The page for paying does not work."; exit 1; }
grep -q "<script" <<< "$p" && { echo "The file is clean, but the website is still running the old version. Restart it."; exit 1; }
curl -s -m 4 http://localhost/ | grep -q "<b>$(cat /run/lab/price) euros" || { echo "The shop works, but with an old price. You have gone too far back: there is a more recent clean copy."; exit 1; }
echo "The shop is back, clean and with today's prices."
