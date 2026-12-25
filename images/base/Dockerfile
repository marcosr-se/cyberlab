# Common ground for every target machine.
FROM debian:bookworm-slim
# Without it, Java 17 does not read a program that has an accent or a drawing in its notes.
ENV LANG=C.UTF-8
# man pages are part of the lessons, and the slim image throws them away by default.
RUN rm -f /etc/dpkg/dpkg.cfg.d/docker && mkdir -p /usr/share/man/man1 \
 && apt-get update && apt-get install -y --no-install-recommends \
    procps nano vim-tiny less sudo openssh-server curl iproute2 file netcat-openbsd man-db bsdextrautils \
    openjdk-17-jdk-headless \
 && apt-get install -y --reinstall --no-install-recommends coreutils grep findutils \
 && rm -rf /var/lib/apt/lists/* /etc/ssh/ssh_host_* && mkdir -p /run/sshd /lab /srv/site /usr/local/lib/lab \
 && useradd -m -s /bin/bash www
# Without this, SSH closes the session as soon as you log in: a container has no login records.
RUN sed -i 's/^session *required *pam_loginuid.so/session optional pam_loginuid.so/' /etc/pam.d/sshd
# Small libraries for the websites of the rooms. Street is the internet that this lab does not have.
COPY Web.java Json.java Table.java Card.java Street.java /usr/local/lib/lab/
RUN cd /usr/local/lib/lab && javac -d . *.java
COPY lab-entry lab-flag lab-answer lab-site restart-site /usr/local/sbin/
RUN chmod 700 /usr/local/sbin/lab-* && chmod 755 /usr/local/sbin/restart-site
CMD ["/usr/local/sbin/lab-entry"]
