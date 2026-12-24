FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
COPY beacon.py horn.py build.sh setup.sh services.sh healthy.sh gen.py /lab/
COPY station /usr/local/sbin/station
RUN chmod 700 /lab/* && chmod 755 /usr/local/sbin/station && /lab/build.sh && rm /lab/build.sh /lab/beacon.py /lab/horn.py
