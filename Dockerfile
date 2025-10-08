FROM ubuntu:22.04
RUN apt-get update && apt-get install -y \
    build-essential git autoconf automake libtool pkg-config \
    libncurses5-dev libc6-dev-armhf-cross linux-libc-dev-armhf-cross \
    binutils-arm-linux-gnueabihf gcc-arm-linux-gnueabihf g++-arm-linux-gnueabihf \
    qemu-system-arm curl wget xz-utils bison flex imagemagick \
    iproute2 net-tools iptables  # изменил iptables-legacy на iptables
RUN echo 'net.ipv4.ip_forward=1' >> /etc/sysctl.conf
WORKDIR /workspace
CMD ["/bin/bash"]
