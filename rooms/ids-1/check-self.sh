timeout 3 bash -c "</dev/tcp/localhost/5432" 2>/dev/null || { echo "The shop cannot talk to its own database: the rule for lo is missing."; exit 1; }
timeout 3 bash -c "</dev/tcp/office/22" 2>/dev/null || { echo "The server cannot start conversations: the answers do not come in. The rule with «established» is missing."; exit 1; }
echo "The shop for everybody, two doors for the office, and the database for nobody."
