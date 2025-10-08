#!/bin/bash
sudo ip link set dev tap0 down 2>/dev/null
sudo ip link delete tap0 2>/dev/null
sudo iptables -t nat -D POSTROUTING -s 192.168.1.0/24 -o enp0s3 -j MASQUERADE 2>/dev/null || true
sudo iptables -D FORWARD -i tap0 -o enp0s3 -j ACCEPT 2>/dev/null || true
sudo iptables -D FORWARD -i enp0s3 -o tap0 -m state --state RELATED,ESTABLISHED -j ACCEPT 2>/dev/null || true
sudo route del -net 192.168.1.0 netmask 255.255.255.0 dev tap0 2>/dev/null || true
