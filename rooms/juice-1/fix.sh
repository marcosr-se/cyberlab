# Six that are solved only by looking, to prove that the counter works.
ask() { curl -s -m 10 -o /dev/null "http://localhost/$1"; }
ask assets/public/images/padding/1px.png; ask assets/public/images/padding/81px.png; ask rest/nothing-here; ask metrics; ask ftp/acquisitions.md; ask .well-known/security.txt
sleep 3
