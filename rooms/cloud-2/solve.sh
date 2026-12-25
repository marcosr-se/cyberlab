cd ~
echo "verb=aws lambda get-function-configuration"
echo "open=$(grep -l 'ForAllValues\|0\.0\.0\.0/0\|StringNotEquals\|ArnNotLike' old/*.json | cut -d/ -f2 | cut -d. -f1)"
echo "outsider=$(grep 'AssumeRoleWithWebIdentity.*role/deploy' calls.log | awk '{print $3}' | sort -u | grep -v 'repo:lantern/' | cut -d: -f2)"
echo "took=$(grep 'run-1 .*GetObject.* ok$' calls.log | awk '{print $5}' | sed 's|.*/||')"
