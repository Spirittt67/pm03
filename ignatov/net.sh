#!/bin/bash
# root: bash net.sh 1  (red1, прокси)  |  bash net.sh 2  (red2, Apache + CA)
N="$1"; IF="${2:-enp6s19}"
[ "$N" = 1 ] || [ "$N" = 2 ] || { echo "Использование: bash net.sh 1|2 [интерфейс]"; exit 1; }
ip link show "$IF" >/dev/null 2>&1 || { echo "Нет интерфейса $IF, смотри: ip -br a"; exit 1; }

hostnamectl set-hostname "red$N"

if systemctl is-active -q NetworkManager; then
  nmcli con delete exam 2>/dev/null
  nmcli con add type ethernet ifname "$IF" con-name exam ipv4.method manual ipv4.addresses "172.28.9.$N/24" connection.autoconnect-priority 10
  nmcli con up exam
else
  mkdir -p "/etc/net/ifaces/$IF"
  printf 'TYPE=eth\nBOOTPROTO=static\nDISABLED=no\nNM_CONTROLLED=no\n' > "/etc/net/ifaces/$IF/options"
  echo "172.28.9.$N/24" > "/etc/net/ifaces/$IF/ipv4address"
  systemctl restart network
fi

sed -i '/ignatov\.aitu/d' /etc/hosts
echo "172.28.9.1 red1.ignatov.aitu red1 ignatov.aitu" >> /etc/hosts
echo "172.28.9.2 red2.ignatov.aitu red2" >> /etc/hosts

id user >/dev/null 2>&1 || { useradd -m -G wheel user; echo 'user:123' | chpasswd; }
systemctl enable --now sshd
ip -br a
echo "Готово. Теперь: reboot"
