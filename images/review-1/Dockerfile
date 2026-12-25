FROM cyberlab/base
RUN useradd -m -s /bin/bash student
COPY pages /lab/pages
COPY Shop.java Visit.java Try.java /usr/local/lib/lab/
COPY setup.sh /lab/setup.sh
RUN chmod 700 /lab/setup.sh /lab/pages && chmod 600 /usr/local/lib/lab/Try.java
