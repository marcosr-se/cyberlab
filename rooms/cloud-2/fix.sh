cd /home/student/policies
sed -i.old 's/arn:aws:iam::\*:role/arn:aws:iam::111122223333:role/' queue.json
cat > photos.json <<'J'
{
  "Version": "2012-10-17",
  "Statement": [
    { "Effect": "Allow", "Principal": "*", "Action": "s3:GetObject", "Resource": "arn:aws:s3:::lantern-photos/products/*" },
    { "Effect": "Allow", "Principal": {"AWS": "arn:aws:iam::111122223333:role/website"}, "Action": "s3:GetObject", "Resource": "arn:aws:s3:::lantern-photos/clients/*" }
  ]
}
J
sed -i.old 's|\(.*\)"token.actions.githubusercontent.com:aud": "sts.amazonaws.com"|&,\
\1"token.actions.githubusercontent.com:sub": "repo:lantern/shop:ref:refs/heads/main"|' deploy.json
rm -f ./*.old
