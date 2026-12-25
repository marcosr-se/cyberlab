#!/bin/bash
# The drawer of the keys of Lantern: a small authority of the company, twelve certificates, and one key where it should not be.
set -e
H=${H:-/home/student}; K=$H/keys; C=$K/company; W=$(mktemp -d)
mkdir -p $C/issued $C/copies $K/panel $K/found
cd "$W"
date_in() { date -u -d "@$(( $(date +%s) + $1 ))" +%Y%m%d%H%M%SZ; }

cat > $C/company.cnf <<C
# How the authority of Lantern signs. Nothing here has to be changed.
[ ca ]
default_ca = lantern
[ lantern ]
dir              = $C
database         = \$dir/index.txt
serial           = \$dir/serial
crlnumber        = \$dir/crlnumber
new_certs_dir    = \$dir/copies
certificate      = \$dir/middle.crt
private_key      = \$dir/middle.key
default_md       = sha256
default_days     = 90
default_crl_days = 7
unique_subject   = no
policy           = names
x509_extensions  = website
# The names that the request asks for (subjectAltName) go into the certificate
copy_extensions  = copy
[ names ]
commonName       = supplied
[ website ]
basicConstraints = critical, CA:FALSE
keyUsage         = critical, digitalSignature
extendedKeyUsage = serverAuth
C
cat > top.cnf <<C
[ req ]
distinguished_name = dn
prompt = no
[ dn ]
CN = Lantern Root
[ top ]
basicConstraints = critical, CA:TRUE
keyUsage = critical, keyCertSign, cRLSign
[ mid ]
basicConstraints = critical, CA:TRUE, pathlen:0
keyUsage = critical, keyCertSign, cRLSign
C
ec() { openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out "$1" 2>/dev/null; }

# The root signs the middle one, and then goes back to the safe: its key does not stay in this machine
ec root.key; openssl req -x509 -new -key root.key -days 3650 -config top.cnf -extensions top -out $C/root.crt
ec $C/middle.key; openssl req -new -key $C/middle.key -subj "/CN=Lantern Websites" -config top.cnf -out middle.csr
openssl x509 -req -in middle.csr -CA $C/root.crt -CAkey root.key -set_serial 2 -days 1825 -extfile top.cnf -extensions mid -out $C/middle.crt 2>/dev/null
: > $C/index.txt; echo 1001 > $C/serial; echo 01 > $C/crlnumber

# issue NAME LIFE_IN_SECONDS KEY OUT: with the dates that the story needs
issue() {
  openssl req -new -key "$3" -subj "/CN=$1.lantern.example" -addext "subjectAltName=DNS:$1.lantern.example" -out r.csr 2>/dev/null
  openssl ca -config $C/company.cnf -batch -notext -startdate "$(date_in $(( $2 - 7776000 )))" -enddate "$(date_in "$2")" -in r.csr -out "$4" 2>/dev/null
}
ec $K/panel/panel.key; issue panel -$(( 28800 + RANDOM % 9000 )) $K/panel/panel.key $K/panel/panel.crt
names=($(shuf -e mail wiki files orders tickets photos salaries printers calendar stock phones doors))
soon=${names[0]}; lost=${names[1]}
for n in "${names[@]}"; do
  if [ $n = $soon ]; then life=$(( (6 + RANDOM % 14) * 86400 )); else life=$(( (33 + RANDOM % 50) * 86400 )); fi
  ec $n.key; issue $n $(( life + RANDOM % 40000 )) $n.key $C/issued/$n.crt
done
rm -rf $C/copies; mkdir $C/copies; rm -f $C/*.old $C/*.attr.old
lab-answer next "$soon"
lab-answer lost "$lost"

# A file of settings that Leo found in an old laptop, with a key inside
{ echo "# settings of $(shuf -n1 -e 2024 2025), copied by hand. DELETE LATER"; echo "language=en"; echo "colour=green"; cat $lost.key; } > $K/found/old-settings.txt
openssl ca -config $C/company.cnf -gencrl -out $C/company.crl 2>/dev/null

mkdir -p /run/lab; cp $C/root.crt $C/middle.crt /run/lab/; echo "$lost" > /run/lab/lost
openssl pkey -in $K/panel/panel.key -pubout > /run/lab/old.pub
openssl x509 -in $C/issued/$lost.crt -noout -serial | cut -d= -f2 > /run/lab/serial
cd /; rm -rf "$W"
chmod 600 $C/middle.key $K/panel/panel.key $K/found/old-settings.txt
chown -R student:student $H
