set -e
cat > /etc/audit/rules.d/lantern.rules <<'R'
-a always,exit -F path=/srv/people/salaries.csv -F perm=r -F auid>=1000 -F auid!=unset -k people
-w /etc/sudoers.d -p wa -k sudoers
-a always,exit -F arch=b64 -S execve -F euid=0 -F auid>=1000 -F auid!=unset -k asroot
R
{ read -r folder; read -r who; read -r group; read -r library; } < /run/lab/case
sed -i "s#^}#  $folder/** r,\n}#" /etc/apparmor.d/labels
sed -i -E 's/^#password/password /; s/pam_unix.so obscure/pam_unix.so obscure use_authtok/' /etc/pam.d/common-password
sed -i 's/^minlen.*/minlen = 12/' /etc/security/pwquality.conf
chown root:root "$library"; chmod 755 "$library"
gpasswd -d "$who" "$group"
