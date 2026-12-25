# The image of the project itself, made on the same Debian as ours (bookworm). Only what is needed to run is taken from it.
FROM zeek/zeek:7.0.11@sha256:293106c2636f6f8b04f108a3d5b10c1c838a8aa1e12ddc508271e9e96d5a6cbf AS zeek
RUN rm -rf /usr/local/zeek/lib/*.a /usr/local/zeek/lib/cmake /usr/local/zeek/include

FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 openssl && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
# The libraries that the program asks for, with the names of its own Dockerfile.
RUN apt-get update && apt-get install -y --no-install-recommends libmaxminddb0 libnode108 libpcap0.8 libssl3 libuv1 zlib1g libstdc++6 && rm -rf /var/lib/apt/lists/*
COPY --from=zeek /usr/local/zeek/bin/zeek /usr/local/zeek/bin/zeek-cut /usr/local/zeek/bin/
COPY --from=zeek /usr/local/zeek/lib /usr/local/zeek/lib
COPY --from=zeek /usr/local/zeek/share/zeek /usr/local/zeek/share/zeek
COPY --from=zeek /usr/local/zeek/share/spicy /usr/local/zeek/share/spicy
COPY --from=zeek /usr/local/zeek/share/hilti /usr/local/zeek/share/hilti
RUN ln -s /usr/local/zeek/bin/zeek /usr/local/zeek/bin/zeek-cut /usr/local/bin/ && zeek --version
COPY setup.sh gen.py netpcap.py /lab/
RUN chmod 700 /lab/*
