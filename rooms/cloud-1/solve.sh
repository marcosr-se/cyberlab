cd ~
echo "whose=c"; echo "marks=CEBAD"; echo "where=CFAEBD"; echo "posture=ABD"
echo "folder=$(cloud iam get-user-policy --user-name leo --policy-name leo | grep -A 1 DeleteObject | grep Resource | cut -d'/' -f2)"
base=$(cloud iam get-user-policy --user-name sara --policy-name sara | grep -o ':::[a-z-]*' | head -1 | tr -d ':')
echo "star=$(cloud s3 ls | awk '{print $3}' | grep "^$base" | grep -vx "$base")"
n=0
for f in $(cloud s3 ls s3://lantern-office --recursive | awk '{print $4}'); do
  cloud iam simulate-principal-policy --policy-source-arn arn:aws:iam::111122223333:user/omar --action-names s3:GetObject --resource-arns "arn:aws:s3:::lantern-office/$f" | grep -q '"allowed"' && n=$((n + 1))
done
echo "count=$n"
# with no key at all: which bucket shows its list, and which file of it has a secret inside
for b in $(cloud s3 ls | awk '{print $3}'); do
  for f in $(cloud --no-sign-request s3 ls "s3://$b" --recursive 2>/dev/null | awk '{print $4}'); do
    cloud --no-sign-request s3 cp "s3://$b/$f" - 2>/dev/null | grep -q '^secret' && { echo "open=$f"; leak=$f; }
  done
done
cloud s3 cp s3://lantern-trail/calls.log calls.log > /dev/null
echo "stranger=$(grep "$leak" calls.log | awk '{print $2}' | sort -u)"
