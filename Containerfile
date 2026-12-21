# xhu gaming OS – bygger på Bazzite
ARG BASE_IMAGE=ghcr.io/ublue-os/bazzite:stable
FROM ${BASE_IMAGE}

# Egna filer (bakgrunder, configs m.m.) kopieras in i systemet
COPY system_files/ /

# Paket och inställningar
COPY build_files/build.sh /tmp/build.sh
RUN chmod +x /tmp/build.sh && /tmp/build.sh && rm -f /tmp/build.sh && \
    ostree container commit

RUN bootc container lint
