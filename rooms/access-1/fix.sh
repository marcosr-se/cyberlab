set -e
sed -i 's|^\( *\)if (invoice == null) return Web.page(404, "Invoice not found", "");|&\n\1if (!invoice.owner().equals(user)) return Web.page(404, "Invoice not found", "");|' /srv/site/App.java
grep -c 'invoice.owner().equals(user)' /srv/site/App.java
restart-site
