# xhu gaming OS – bygger på Bazzite
ARG BASE_IMAGE=ghcr.io/ublue-os/bazzite:stable

# Våra filer hålls i ett separat steg så att de inte blir extra lager
FROM scratch AS ctx
COPY build_files /build_files
COPY system_files /system_files

FROM ${BASE_IMAGE}

# Allt i ett lager: egna filer + build.sh
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    cp -a /ctx/system_files/. / && \
    bash /ctx/build_files/build.sh && \
    ostree container commit && \
    bootc container lint
