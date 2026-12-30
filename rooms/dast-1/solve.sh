cd /srv/guard
guard plan.yaml >&2
alerts report.json >&2
echo "where=$(alerts report.json 40012 | sed -n 's/^ *param: *//p' | sort -u)"
cut -d' ' -f5 /var/log/site/access.log | cut -d'?' -f1 | sort -u > /tmp/visited
echo "unseen=$(grep -vxFf /tmp/visited pages.txt)"
echo "token=$(grep -o "name=.\?\"_csrf" /srv/site/App.java | head -1 | grep -o _csrf)"
echo "never=C"
