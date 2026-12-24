cat > /home/student/weekend/hidden.yml <<'T'
title: Something decoded goes directly to a shell
logsource:
  category: process
detection:
  selection:
    command|contains:
      - 'base64 -d | sh'
      - 'base64 -d | bash'
  condition: selection
level: high
T
chown student:student /home/student/weekend/hidden.yml; cd /home/student/weekend; sigma-try hidden.yml
