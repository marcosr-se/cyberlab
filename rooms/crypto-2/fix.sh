cd /home/student/keys
as() { runuser -u student -- env HOME=/home/student "$@"; }
as bash -c '
openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out panel/new.key 2>/dev/null
openssl req -new -key panel/new.key -subj "/CN=panel.lantern.example" -addext "subjectAltName=DNS:panel.lantern.example,DNS:status.lantern.example" -out panel/new.csr
openssl ca -config company/company.cnf -batch -notext -in panel/new.csr -out panel/new.crt 2>/dev/null
cat panel/new.crt company/middle.crt > panel/panel.crt; mv panel/new.key panel/panel.key; chmod 600 panel/panel.key
panel-tls restart
openssl pkey -in found/old-settings.txt -pubout > ~/lost.pub
for f in company/issued/*.crt; do openssl x509 -in $f -noout -pubkey | cmp -s - ~/lost.pub && openssl ca -config company/company.cnf -revoke $f -crl_reason keyCompromise 2>/dev/null; done
openssl ca -config company/company.cnf -gencrl -out company/company.crl 2>/dev/null
'
