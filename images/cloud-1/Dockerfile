FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student && useradd -r -s /usr/sbin/nologin nube
# The cloud is another user, so nobody can read its keys from the terminal. The only way to talk to it is one request, and one answer.
COPY nube.py /usr/local/lib/nube/nube.py
COPY cloud /usr/local/bin/
RUN echo 'student ALL=(nube) NOPASSWD: /usr/local/lib/nube/nube.py ""' > /etc/sudoers.d/nube && chmod 440 /etc/sudoers.d/nube && visudo -c \
 && chmod 755 /usr/local/bin/cloud /usr/local/lib/nube/nube.py
COPY setup.sh gen.py labels.py nube.py /lab/
RUN chmod 700 /lab/*
