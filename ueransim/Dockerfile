# Dockerfile para UERANSIM
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential cmake git curl ca-certificates pkg-config \
        libsctp-dev lksctp-tools iproute2 iputils-ping net-tools \
        iptables netcat-openbsd ethtool \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
RUN git clone --depth 1 --branch v3.2.6 https://github.com/aligungr/UERANSIM.git UERANSIM \
    && cd UERANSIM \
    && make -j"$(nproc)"

WORKDIR /src/UERANSIM/build