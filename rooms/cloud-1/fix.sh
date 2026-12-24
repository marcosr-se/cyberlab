set -e
cd ~student 2>/dev/null || cd ~
as() { if [ "$(id -u)" = 0 ]; then setpriv --reuid student --regid student --init-groups env HOME=/home/student "$@"; else "$@"; fi; }
site=$(grep -o 'of the bucket [a-z-]*' README.txt | cut -d' ' -f4)
W=$(mktemp -d); chmod 755 "$W"
# the bucket: everybody reads one folder
cat > "$W/site.json" <<P
{"Version": "2012-10-17", "Statement": [
  {"Sid": "Website", "Effect": "Allow", "Principal": "*", "Action": "s3:GetObject", "Resource": "arn:aws:s3:::$site/public/*"}]}
P
as cloud s3api put-bucket-policy --bucket "$site" --policy "file://$W/site.json"
# from a key to a role: first the role, then a test, and at the end the key
machine=$(as cloud ec2 describe-instances | grep InstanceId | cut -d'"' -f4)
as cloud ec2 associate-iam-instance-profile --instance-id "$machine" --iam-instance-profile Name=labels > /dev/null
key=$(grep '^key_id' labels/settings.ini | awk '{print $3}')
grep -vE '^(key_id|secret)' labels/settings.ini > "$W/settings.ini"; cat "$W/settings.ini" > labels/settings.ini
as python3 labels/labels.py
as cloud iam update-access-key --user-name labels --access-key-id "$key" --status Inactive
# only what the record says
cat > "$W/labels.json" <<'P'
{"Version": "2012-10-17", "Statement": [
  {"Effect": "Allow", "Action": "s3:ListBucket", "Resource": "arn:aws:s3:::lantern-orders"},
  {"Effect": "Allow", "Action": "s3:GetObject", "Resource": "arn:aws:s3:::lantern-orders/new/*"},
  {"Effect": "Allow", "Action": "s3:PutObject", "Resource": ["arn:aws:s3:::lantern-orders/labels/*", "arn:aws:s3:::lantern-reports/*"]}]}
P
as cloud iam put-role-policy --role-name labels --policy-name labels --policy-document "file://$W/labels.json"
as python3 labels/labels.py --month
