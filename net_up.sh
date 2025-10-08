#!/bin/bash
KERNEL=/workspace/linux/arch/arm/boot/zImage  # если есть ядро, иначе убери
DTB=/workspace/linux/arch/arm/boot/dts/vexpress-v2p-ca9.dtb
INITRAMFS=/workspace/busybox/initramfs_ssh.cpio.gz
HOST_IP=192.168.1.1
TARGET_IP=192.168.1.101
NET_NUMBER=192.168.1.0
NET_MASK=255.255.255.0
if ip link show tap0 >/dev/null 2>&1; then
  echo "tap0 already exists, trying to reuse or clean..."
  sudo ip link set dev tap0 down 2>/dev/null
  sudo ip link delete tap0 2>/dev/null
fi
sudo ip tuntap add dev tap0 mode tap user $(whoami)
sudo ip link set dev tap0 up
sudo ifconfig tap0 ${HOST_IP}
sudo route add -net ${NET_NUMBER} netmask ${NET_MASK} dev tap0 2>/dev/null || true
sudo sh -c "echo 1 > /proc/sys/net/ipv4/ip_forward"
sudo iptables -A FORWARD -i tap0 -o enp0s3 -j ACCEPT  # подставь свой интерфейс
sudo iptables -A FORWARD -i enp0s3 -o tap0 -m state --state RELATED,ESTABLISHED -j ACCEPT
sudo iptables -t nat -A POSTROUTING -s 192.168.1.0/24 -o enp0s3 -j MASQUERADE
sudo qemu-system-arm -M vexpress-a9 -m 512 -kernel $KERNEL -dtb $DTB -initrd $INITRAMFS -append "console=ttyAMA0 rdinit=/sbin/init" -nographic -net nic -net tap,ifname=tap0,script=no -audiodev none,id=snd0
