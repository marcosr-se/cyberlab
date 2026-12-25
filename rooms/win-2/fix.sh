cd /home/student/audit
# The wide lines out, and a line for the team that worked only because of them
f=$(grep 'Shares.*,NTFS,Authenticated Users,Modify' permissions.csv | grep -v Catalogue | cut -d, -f1)
sed 's/^\(.*,NTFS,Authenticated Users\),Modify,/\1,Read \& execute,/' permissions.csv | grep -vF "$f,NTFS,Authenticated Users" > .x
grep -F ",$f," needs.csv | while IFS=, read -r team folder what; do
  grep -qF "$f,NTFS,$team," .x || { [ "$what" = change ] && r=Modify || r='Read & execute'; echo "$f,NTFS,$team,$r,here"; }
done > .y
cat .x .y > permissions.csv
sed 's/; Authenticated Users$//' services.csv > .x; cat .x > services.csv
cat baseline.csv > policy.csv
macro=$(tail -1 asr-audit.csv | cut -d, -f3)
echo "SRV-FILES,Configure SMB v1 server,Enabled,an old device only speaks SMBv1,Ada,2027-02-03" >> exceptions.csv
echo "$macro,ASR: Block all Office applications from creating child processes,Audit,Excel starts a program of accounts,Ada,2027-01-29" >> exceptions.csv
rm -f .x .y
