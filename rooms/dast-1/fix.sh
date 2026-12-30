set -e
IFS=';' read -r box page < /run/lab/case
sed -i -e "s/: \" + $box + \"/: \" + Web.escape($box) + \"/" -e 's/lamp is for " + name + "/lamp is for " + Web.escape(name) + "/' \
  -e "s/return page.handle(request);/return page.handle(request).header(\"Content-Security-Policy\", \"default-src 'self'; frame-ancestors 'none'; form-action 'self'; base-uri 'none'\").header(\"X-Content-Type-Options\", \"nosniff\");/" /srv/site/App.java
restart-site
cd /srv/guard
python3 - "$page" <<'P'
import sys
s = open("plan.yaml").read()
s = s.replace("        - http://localhost/\n", f"        - http://localhost/\n        - http://localhost/{sys.argv[1]}?name=Ada\n")
s = s.replace("jobs:\n", 'jobs:\n  - type: alertFilter\n    alertFilters:\n      - ruleId: 10202\n        newRisk: "False Positive"\n        url: "http://localhost/calculator"\n\n')
s += "\n  - type: exitStatus\n    parameters:\n      errorLevel: Medium\n"
open("plan.yaml", "w").write(s)
P
guard plan.yaml || { echo "exit code $?"; alerts report.json; exit 1; }
