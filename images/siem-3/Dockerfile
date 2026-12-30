# OpenSearch, the engine that many SIEM have inside, in its small version. Its records are made at each start.
FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates python3 jq && rm -rf /var/lib/apt/lists/* && useradd -m -s /bin/bash student
RUN case $(dpkg --print-architecture) in \
      arm64) f=arm64 h=5dd1355ff77dadb2a8d855f21156e42545df3e63a25299928591f9dd1e42519e60549d7d205c16af7290642460f9ca9fe6651fa30b2ce45aa408594eeec42115;; \
      amd64) f=x64 h=c9d0864196d1f88f13c9aa57629ee01da3c5f5204d6fde6ba6028ca5b1846fa3bbe9c8c671836bec6d73e0d1080454cb72383e3f8106156e5da5bf7578175105;; \
    esac \
 && curl -fsSL -o /tmp/os.tgz "https://artifacts.opensearch.org/releases/core/opensearch/3.10.1/opensearch-min-3.10.1-linux-$f.tar.gz" \
 && echo "$h  /tmp/os.tgz" | sha512sum -c - \
 && mkdir /opt/opensearch && tar xzf /tmp/os.tgz -C /opt/opensearch --strip-components=1 && rm /tmp/os.tgz
COPY opensearch.yml /opt/opensearch/config/
RUN chown -R www:www /opt/opensearch
COPY lookup siem /usr/local/bin/
COPY door-pipeline.json door-index.json last.json reindex.json /home/student/
COPY setup.sh services.sh healthy.sh gen.py /lab/
RUN chmod 700 /lab/* && chmod 755 /usr/local/bin/lookup /usr/local/bin/siem && chown -R student:student /home/student
