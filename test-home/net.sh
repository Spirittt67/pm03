#!/bin/bash
# ДОМ. root: bash net-home.sh 1 (srv-1) | bash net-home.sh 2 (srv-2)
N="$1"; IF="${2:-enp0s8}"
[ "$N" = 1 ] || [ "$N" = 2 ] || { echo "Использование: bash net-home.sh 1|2 [интерфейс]"; exit 1; }
ip link show "$IF" >/dev/null 2>&1 || { echo "Нет интерфейса $IF, смотри: ip -br a"; exit 1; }

hostnamectl set-hostname "srv-$N.max33.aitu"

if systemctl is-active -q NetworkManager; then
  nmcli con delete exam 2>/dev/null
  nmcli con add type ethernet ifname "$IF" con-name exam ipv4.method manual ipv4.addresses "172.28.1.$N/24" connection.autoconnect-priority 10
  nmcli con up exam
else
  mkdir -p "/etc/net/ifaces/$IF"
  printf 'TYPE=eth\nBOOTPROTO=static\nDISABLED=no\nNM_CONTROLLED=no\n' > "/etc/net/ifaces/$IF/options"
  echo "172.28.1.$N/24" > "/etc/net/ifaces/$IF/ipv4address"
  systemctl restart network
fi

sed -i '/ max33.aitu$/d' /etc/hosts
echo "172.28.1.1 max33.aitu" >> /etc/hosts

id user >/dev/null 2>&1 || { useradd -m -G wheel user; echo 'user:123' | chpasswd; }
systemctl enable --now sshd
ip -br a
echo "Готово. Теперь: reboot"