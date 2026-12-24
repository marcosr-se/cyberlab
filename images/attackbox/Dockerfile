FROM kalilinux/kali-rolling
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    nmap hydra john sqlmap gobuster ffuf dirb curl netcat-openbsd socat openssh-client sshpass \
    dnsutils iproute2 iputils-ping tcpdump jq python3 nano vim-tiny less file man-db procps sudo \
    ca-certificates bash-completion libcap2-bin \
 && rm -rf /var/lib/apt/lists/* \
 # Kali gives nmap extra kernel capabilities that a container does not have, and it would refuse to run.
 && { setcap -r /usr/lib/nmap/nmap || true; } \
 && useradd -m -s /bin/bash hacker && echo 'hacker ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/hacker
# Kali's own "nmap" command always asks for those capabilities. Call the real program instead: a normal user
# gets a normal scan, and "sudo nmap" still gets the advanced ones. The last line proves it while building.
RUN printf '#!/bin/sh\nexec /usr/lib/nmap/nmap "$@"\n' > /usr/local/bin/nmap && chmod 755 /usr/local/bin/nmap \
 && su hacker -c "/usr/local/bin/nmap -p 22 127.0.0.1" | grep -q "1 host up"
COPY lab-passwords.txt lab-paths.txt /usr/share/wordlists/
RUN printf '%s\n' "PS1='\[\e[32m\]\u@attackbox\[\e[0m\]:\w\\$ '" "alias ls='ls --color=auto' ll='ls -la'" 'export TARGET=10.13.37.10' >> /home/hacker/.bashrc
CMD ["sleep", "infinity"]
