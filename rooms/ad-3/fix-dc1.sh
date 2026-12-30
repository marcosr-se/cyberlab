IFS=';' read -r told easy secret stamp group hidden a b closed back < /run/lab/case
set -e
samba-tool group removemembers "Domain Admins" "$group"
for n in $a $b; do samba-tool user disable "$n"; done
samba-tool user setpassword "$told" --random-password
edit() { cat > /run/lab/edit; chmod 755 /run/lab/edit; samba-tool user edit "$1" --editor=/run/lab/edit; }
printf '#!/bin/bash\nsed -i "/^description:/d" "$1"\n' | edit "$told"
printf '#!/bin/bash\nsed -i "s/^userAccountControl: .*/userAccountControl: 512/" "$1"\n' | edit "$easy"
samba-tool domain passwordsettings set --min-pwd-length=14 --max-pwd-age=0 --account-lockout-threshold=10 --account-lockout-duration=15 --reset-account-lockout-after=15
