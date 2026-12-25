cd /home/student/office
f=$(grep -m1 '"excludeUsers"' policies.json | sed 's/.*"printer", "\([a-z]*\)".*/\1/')
sed -e 's/enabledForReportingButNotEnforced/enabled/' -e "s/\"printer\", \"$f\"/\"printer\"/" -e 's/\["Office365"\]/["All"]/' -e 's/\["other"\]/["exchangeActiveSync", "other"]/' \
 -e 's/"excludeLocations": \[\]/"excludeLocations": ["AllTrusted"]/' -e 's/"OR", "builtInControls": \["mfa", "compliantDevice"\]/"AND", "builtInControls": ["mfa", "compliantDevice"]/' policies.json > .x
awk '/4 Administrators/ {last=1} last {sub(/"excludeUsers": \[\]/, "\"excludeUsers\": [\"emergency-1\", \"emergency-2\"]")} {print}' .x > policies.json; rm -f .x
