cd /home/student/rules
cat > download.yml <<'T'
title: Something is downloaded into the temporary folder
logsource:
  category: process
detection:
  selection:
    program|endswith:
      - '/curl'
      - '/wget'
    command|contains: '/tmp/'
  condition: selection
level: medium
T
cat > account.yml <<'T'
title: A new account
logsource:
  category: process
detection:
  selection:
    program|endswith: '/useradd'
  filter:
    parent: '/opt/hr/sync.sh'
  condition: selection and not filter
level: medium
T
cat > leak.yml <<'T'
title: The website delivers a file that should not be public
logsource:
  category: web
detection:
  selection:
    page|endswith:
      - '.zip'
      - '.sql'
      - '.bak'
    status: 200
  filter:
    page|startswith: '/downloads/'
  condition: selection and not filter
level: high
T
chown student:student *.yml
for r in example download account leak; do setpriv --reuid student --regid student --init-groups sigma-try $r.yml; done
