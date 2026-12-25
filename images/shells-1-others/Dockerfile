FROM cyberlab/base
COPY Others.java services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh && javac -d /lab /lab/Others.java
