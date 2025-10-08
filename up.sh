#!/bin/bash

KERNEL=/workspace/linux-6.10/arch/arm/boot/zImage
DTB=/workspace/linux-6.10/arch/arm/boot/dts/arm/vexpress-v2p-ca9.dtb
INITRAMFS=/workspace/busybox/initramfs_ssh.cpio.gz
QEMU_AUDIO_DRV=none
HOST_IP=192.168.1.1
TARGET_IP=192.168.1.101
NET_NUMBER=192.168.1.0
NET_MASK=255.255.255.0


ip tuntap add dev tap0 mode tap user $(whoami)
ip link set dev tap0 up

ifconfig tap0 ${HOST_IP}

route add -net ${NET_NUMBER} netmask ${NET_MASK} dev tap0

sh -c "echo 1 > /proc/sys/net/ipv4/ip_forward"

iptables -A FORWARD -i tap0 -o eth0 -j ACCEPT
iptables -A FORWARD -i eth0 -o tap0 -m state --state RELATED,ESTABLISHED -j ACCEPT
iptables -t nat -A POSTROUTING -s 192.168.1.0/24 -o eth0 -j MASQUERADE

qemu-system-arm -M vexpress-a9 -m 512 -kernel $KERNEL  -append "console=ttyAMA0 init=/init loglevel=3 quiet" -dtb $DTB -initrd $INITRAMFS -nographic -net nic -net tap,ifname=tap0,script=no
