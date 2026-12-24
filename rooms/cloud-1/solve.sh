cd ~
echo "whose=c"
photos=$(cloud iam get-user-policy --user-name leo --policy-name leo | grep -A 2 DeleteObject | grep Resource | cut -d'/' -f2)
echo "folder=$photos"
base=$(cloud iam get-user-policy --user-name sara --policy-name sara | grep -o ':::[a-z-]*' | head -1 | tr -d ':')
echo "star=$(cloud s3 ls | awk '{print $3}' | grep "^$base" | grep -vx "$base")"
n=0
for f in $(cloud s3 ls s3://lantern-office/ --recursive | awk '{print $4}'); do
  cloud iam simulate-principal-policy --policy-source-arn arn:aws:iam::111122223333:user/omar --action-names s3:GetObject --resource-arns "arn:aws:s3:::lantern-office/$f" | grep -q '"allowed"' && n=$((n + 1))
done
echo "count=$n"
for b in $(cloud s3 ls | awk '{print $3}'); do
  cloud --no-sign-request s3 ls "s3://$b" >/dev/null 2>&1 && echo "open=$b"
done
cloud s3 cp s3://lantern-trail/calls.log calls.log >/dev/null
server=$(grep 'Its address is' README.txt | awk '{print $NF}')
echo "stranger=$(grep user/labels calls.log | awk '{print $2}' | sort | uniq -c | awk '{print $2}' | grep -vx "$server")"
