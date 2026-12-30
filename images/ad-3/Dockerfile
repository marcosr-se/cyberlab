# A real domain controller: Samba, with its own DNS, LDAP and Kerberos. The case is added at each start.
FROM cyberlab/base
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends samba samba-ad-provision samba-dsdb-modules samba-vfs-modules winbind krb5-user libsasl2-modules-gssapi-mit ldb-tools ldap-utils dnsutils \
 && rm -rf /var/lib/apt/lists/* && rm -f /etc/samba/smb.conf \
 && samba-tool domain provision --host-name=dc1 --host-ip=10.13.37.10 --realm=MARSH.EXAMPLE --domain=MARSH --server-role=dc --dns-backend=SAMBA_INTERNAL --option="posix:eadb=/var/lib/samba/private/eadb.tdb" >/dev/null 2>&1 \
 && sed -i -e '/dns forwarder/d' -e 's#^\[global\]#[global]\n\tlog file = /var/log/samba/log.samba\n\tlog level = 1 auth_json_audit:3@/var/log/samba/auth.json#' /etc/samba/smb.conf
COPY krb5.conf /etc/krb5.conf
COPY ldap.conf /etc/ldap/ldap.conf
COPY policy.txt /root/domain/
COPY setup.sh gen.py /lab/
RUN chmod 700 /lab/*
