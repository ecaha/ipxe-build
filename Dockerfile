# syntax=docker/dockerfile:1

FROM debian:trixie

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
     && apt-get install -y --no-install-recommends \
         git build-essential gcc binutils binutils-dev make perl \
         gcc-multilib libc6-dev-i386 \
         mtools genisoimage syslinux isolinux ca-certificates \
         xz-utils zlib1g-dev liblzma-dev libiberty-dev uuid-dev libbz2-dev \
         nasm pkg-config python3 \
     && update-ca-certificates \
     && git config --global --add safe.directory /src/ipxe \
     && rm -rf /var/lib/apt/lists/*

WORKDIR /build

# Copy build helper into image
COPY scripts/build-ipxe.sh /usr/local/bin/build-ipxe
RUN chmod +x /usr/local/bin/build-ipxe \
    && mkdir -p /out /src /build/config

ENTRYPOINT ["/usr/local/bin/build-ipxe"]
