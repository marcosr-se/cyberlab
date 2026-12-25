cd /home/student/domain
# accounts.csv: gMSA where the program can, a new password where it cannot, and nothing that is not needed
awk -F, -v OFS=, 'NR == FNR {can[$1] = $4; to[$1] = $5; next}
  FNR > 1 && ($1 in can) {if (can[$1] == "yes") $2 = "gMSA"; if ($3 < "2026-03") $3 = "2027-02-05"; $5 = "0x18"; $6 = (to[$1] == "-") ? "None" : "Only " to[$1]}
  FNR > 1 {$4 = "Required"} {print}' services.csv accounts.csv > .x; cat .x > accounts.csv
{ grep -vxE 'Domain Admins,(ada|svc-backup)' members.csv; printf '%s\n' "Copies,svc-backup" "Protected Users,ada-admin" "Protected Users,carla-admin"; } > .x; cat .x > members.csv
grep -E '^(Domain Controllers|Administrators|MSOL_[0-9a-f]*),|^Account,|,(Read|Reset Password|Read the name),' rights.csv > .x; cat .x > rights.csv
sed 's/,Supply in the request,a person,/,From the directory,a person,/' templates.csv > .x; cat .x > templates.csv
sed 's/^Domain Admins,.*/Domain Admins,yes,no,no/' logon.csv > .x; cat .x > logon.csv
rm -f .x
