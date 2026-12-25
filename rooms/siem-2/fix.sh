cat > /home/student/rule.kql <<'Q'
Signins
| summarize Failures = countif(Result == "failure"), Ok = countif(Result == "success") by Address
| where Failures > 20 and Ok > 0
Q
cat > /home/student/rule.spl <<'Q'
index=signins result=failure
| bin _time span=1h
| stats dc(user) as people by address, _time
| where people > 10
Q
