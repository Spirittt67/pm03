#!/bin/bash
# srv-1 под root: Nginx reverse proxy с паролем, HTTPS, atop каждые 7 минут
set -e
cd "$(dirname "$0")"
apt-get update
apt-get install -y nginx openssl curl atop openssh-clients

echo "Пароль пользователя user на srv-2:"
rm -rf /root/pki-in
scp -r -o StrictHostKeyChecking=accept-new user@172.28.1.2:/tmp/pki /root/pki-in

mkdir -p /etc/nginx/ssl /etc/nginx/sites-enabled.d
cp /root/pki-in/server.crt /root/pki-in/server.key /etc/nginx/ssl/
chmod 600 /etc/nginx/ssl/server.key
cp /root/pki-in/ca.crt /etc/pki/ca-trust/source/anchors/max33-ca.crt
update-ca-trust
rm -rf /root/pki-in

printf 'admin:%s\n' "$(openssl passwd -apr1 123)" > /etc/nginx/.htpasswd
chmod 644 /etc/nginx/.htpasswd
cp conf/proxy.conf /etc/nginx/sites-enabled.d/proxy.conf

systemctl disable --now httpd2 2>/dev/null || true
nginx -t
systemctl enable nginx
systemctl restart nginx

mkdir -p /var/log/atop
sed "s|ATOP_BIN|$(command -v atop)|" conf/atop-7min.service > /etc/systemd/system/atop-7min.service
systemctl daemon-reload
systemctl enable atop-7min
systemctl restart atop-7min

curl -s -u admin:123 https://max33.aitu
echo "srv-1 готов."
