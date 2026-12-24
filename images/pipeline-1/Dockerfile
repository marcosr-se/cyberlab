FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates git python3 python3-venv && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student \
 && git config --system core.pager cat
# Gitleaks: one program, from its page on GitHub, with the hash that its authors publish.
RUN case $(dpkg --print-architecture) in \
      arm64) f=linux_arm64 h=e4a487ee7ccd7d3a7f7ec08657610aa3606637dab924210b3aee62570fb4b080;; \
      amd64) f=linux_x64 h=551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb;; \
    esac \
 && curl -fsSL -o /tmp/gitleaks.tgz "https://github.com/gitleaks/gitleaks/releases/download/v8.30.1/gitleaks_8.30.1_$f.tar.gz" \
 && echo "$h  /tmp/gitleaks.tgz" | sha256sum -c - \
 && tar xzf /tmp/gitleaks.tgz -C /usr/local/bin gitleaks && rm /tmp/gitleaks.tgz && gitleaks version
# Semgrep, in a folder of its own. pip refuses any package whose hash is not in the list. It takes about 340 MB.
COPY semgrep.lock /lab/
RUN python3 -m venv /opt/semgrep && /opt/semgrep/bin/pip install -q --no-cache-dir --no-compile --disable-pip-version-check \
      --only-binary :all: --require-hashes -r /lab/semgrep.lock && rm /lab/semgrep.lock
COPY semgrep /usr/local/bin/
RUN chmod 755 /usr/local/bin/semgrep && semgrep --version && rm -rf /root/.semgrep
COPY App.java /srv/site/App.java
COPY setup.sh services.sh healthy.sh gen.py /lab/
RUN chmod 700 /lab/*
