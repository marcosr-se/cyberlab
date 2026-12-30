# The pages and the buttons of the security portal of Microsoft, an event subscription of Windows, and the map of ATT&CK. Invented data.
FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* && useradd -m -s /bin/bash student
COPY kql.py wef-try /usr/local/lib/kql/
COPY setup.sh gen.py /lab/
RUN ln -s /usr/local/lib/kql/kql.py /usr/local/bin/kql && ln -s /usr/local/lib/kql/wef-try /usr/local/bin/wef-try && chmod 755 /usr/local/lib/kql/* && chmod 700 /lab/*
