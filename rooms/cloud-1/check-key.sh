# As root, and with the stolen key: what the stranger would try tonight.
S=/var/lib/nube/state.json; [ -f $S ] || S=$HOME/.nube/state.json
read -r key secret <<< "$(python3 -c 'import json, sys; print(*json.load(open(sys.argv[1]))["stolen"])' $S)"
CLOUD_ACCESS_KEY_ID=$key CLOUD_SECRET_ACCESS_KEY=$secret cloud s3 ls >/dev/null 2>&1; a=$?
CLOUD_ACCESS_KEY_ID=$key CLOUD_SECRET_ACCESS_KEY=$secret cloud sts get-caller-identity >/dev/null 2>&1; b=$?
[ $a = 0 ] || [ $b = 0 ] && { echo "The program uses its role, and does not need the key any more. But I have just used the copy of the stranger, and it still opens. Make the key inactive, or delete it."; exit 1; }
echo "The program works with a key that lasts a few hours, and that nobody has to keep. The old one opens nothing."
