cat > /home/student/weekend/hidden.yml <<'T'
title: Something decoded goes directly to a shell
logsource:
  category: process
detection:
  decode:
    command|contains: 'base64 -d'
  shell:
    command|contains:
      - '| sh'
      - '| bash'
  condition: decode and shell
level: high
T
chown student:student /home/student/weekend/hidden.yml; cd /home/student/weekend; sigma-try hidden.yml
