FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates gnupg software-properties-common \
        iproute2 iptables iputils-ping tcpdump netcat-openbsd curl procps ethtool \
    && add-apt-repository -y ppa:open5gs/latest \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        open5gs-nrf open5gs-amf open5gs-smf open5gs-upf open5gs-ausf \
        open5gs-udm open5gs-udr open5gs-pcf open5gs-nssf open5gs-bsf \
    && rm -rf /var/lib/apt/lists/*
