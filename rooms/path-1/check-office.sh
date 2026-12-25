# The folder of the office: the website cannot read it, and the team still can
as() { u=$1; shift; setpriv --reuid "$u" --regid "$u" --init-groups "$@" 2>/dev/null; }
for f in prices suppliers salaries holidays; do
  [ -f /srv/site/office/$f.txt ] || { echo "The file $f.txt is not in its folder any more. The team needs it there."; exit 1; }
  as www cat /srv/site/office/$f.txt > /dev/null && { echo "The user www, which is the website, can still read office/$f.txt"; exit 1; }
  for u in nina leo; do as $u cat /srv/site/office/$f.txt > /dev/null || { echo "Now $u, who is in the team, cannot read office/$f.txt either."; exit 1; }; done
done
[ "$(curl -s -m 5 -o /dev/null -w '%{http_code}' 'http://localhost/manual?file=lamp.txt')" = 200 ] || { echo "The website cannot read its own manuals any more. Only the office has to be closed."; exit 1; }
echo "The team reads its papers, and the website does not."
