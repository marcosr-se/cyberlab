sed -i 's/^AllowTcpForwarding yes/AllowTcpForwarding no/' /etc/ssh/sshd_config
printf '\nMatch User ada\n    AllowTcpForwarding local\n    PermitOpen office:22\n' >> /etc/ssh/sshd_config
sshd -t && station restart ssh
