# The pages: the same text for the visitor, and no notes for the people of the house
cd /home/student/company/website || { echo "I cannot find the folder company/website."; exit 1; }
for f in index team contact; do [ -s $f.html ] || { echo "The page $f.html is not there any more."; exit 1; }; done
[ "$(grep -c '<li>' team.html)" = 6 ] && grep -q '</html>' team.html && grep -q 'Lamps and tools' index.html && grep -q 'team.html' index.html && grep -q 'Harbour street 4' contact.html \
  || { echo "The notes are not the only thing that has gone: some text that the visitor needs is not there any more."; exit 1; }
for f in *.html; do grep -q '<!--\|-->' "$f" && { echo "There is still a note inside $f. The browser does not show it, but anybody can read it."; exit 1; }; done
grep -qi 'on holiday\|extension\|wifi' ./*.html && { echo "You have taken out the marks of a note, and now the note is in the page, for everybody."; exit 1; }
echo "The pages only talk to the visitors."
