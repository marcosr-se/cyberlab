/usr/bin/env try-policy --all /home/student/policies/deploy.json || exit 1
echo "Only the branch main of lantern/shop can publish."
