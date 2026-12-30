# The office of a Kubernetes, without its workshop: the real API server and its database. No node, so nothing runs.
FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates openssl python3 && rm -rf /var/lib/apt/lists/* && useradd -m -s /bin/bash student
RUN case $(dpkg --print-architecture) in \
      arm64) f=arm64 h=ca9ed43ac0d1d8eac0cb7f88b582c0fcc5580845c6ae64b23dd5a04e20e588950182c902f004a2a23d52e55c2948962f36cd2b898b1ae7c00cd9489c8c8f7721;; \
      amd64) f=amd64 h=ee813fab60c2e8bcfbabf09a725f7078738fcacecefb1fb2e2e5a50799631311ee17503830f502033fc345098023c7d492420332898d573667e68417073a17c9;; \
    esac \
 && curl -fsSL -o /tmp/k.tgz "https://github.com/kubernetes-sigs/controller-tools/releases/download/envtest-v1.38.0/envtest-v1.38.0-linux-$f.tar.gz" \
 && echo "$h  /tmp/k.tgz" | sha512sum -c - \
 && tar xzf /tmp/k.tgz -C /tmp && install -m 755 /tmp/controller-tools/envtest/* /usr/local/bin/ && rm -rf /tmp/k.tgz /tmp/controller-tools
COPY calls /usr/local/bin/
COPY web.yaml wall.yaml /home/student/
COPY setup.sh services.sh healthy.sh gen.py audit-policy.yaml /lab/
RUN chmod 700 /lab/*.sh /lab/gen.py && chmod 755 /usr/local/bin/calls && chown -R student:student /home/student
