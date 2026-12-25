FROM cyberlab/base
# PowerShell is open source and it also runs on Linux.
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates libicu72 libssl3 libgssapi-krb5-2 libstdc++6 zlib1g \
 && case "$(dpkg --print-architecture)" in arm64) a=arm64;; amd64) a=x64;; esac \
 && curl -fsSL -o /tmp/pwsh.tgz "https://github.com/PowerShell/PowerShell/releases/download/v7.4.6/powershell-7.4.6-linux-$a.tar.gz" \
 && mkdir -p /opt/powershell && tar xzf /tmp/pwsh.tgz -C /opt/powershell && chmod 755 /opt/powershell/pwsh \
 && ln -s /opt/powershell/pwsh /usr/local/bin/pwsh && rm -rf /tmp/pwsh.tgz /var/lib/apt/lists/*
ENV POWERSHELL_TELEMETRY_OPTOUT=1 POWERSHELL_UPDATECHECK=Off
RUN pwsh -NoProfile -Command "1 + 1" | grep -q 2 && useradd -m -s /bin/bash student
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/*
COPY try-monday /usr/local/bin/
COPY setup.sh gen.py /lab/
RUN chmod 700 /lab/* && chmod 755 /usr/local/bin/try-monday
