FROM ubuntu:26.04

# 32-bit support for steamcmd + base packages, in one layer
RUN dpkg --add-architecture i386 && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        wget \
        lib32gcc-s1 && \
    rm -rf /var/lib/apt/lists/*

RUN useradd -m sboxserver
USER sboxserver

RUN mkdir -p /home/sboxserver/steamcmd \
             /home/sboxserver/sbox_server \
             /home/sboxserver/.steam/sdk64

WORKDIR /home/sboxserver/steamcmd
RUN wget -qO- https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz | tar -xz

# First run lets steamcmd update itself
RUN ./steamcmd.sh +login anonymous +quit

RUN ./steamcmd.sh \
    +force_install_dir /home/sboxserver/sbox_server \
    +login anonymous \
    +app_update 1892930 validate \
    +quit

# Steam client binaries aren't shipped with the server, so link them (verify path in docs)
RUN ln -s /home/sboxserver/steamcmd/linux64/steamclient.so \
          /home/sboxserver/.steam/sdk64/steamclient.so

WORKDIR /home/sboxserver
COPY --chown=sboxserver:sboxserver --chmod=755 startup.sh .

ENV SBOX_GAME="facepunch.sandbox" \
    SBOX_MAP="facepunch.flatgrass" \
    SBOX_HOSTNAME="s&box Docker Server"\
    PORT="27015" \
    MAXPLAYERS="16" \
    NET_QUERYPORT="27016" \
    GSLT=""

ENTRYPOINT ["./startup.sh"]