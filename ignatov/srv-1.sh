#!/bin/bash
# red1 под root: Nginx reverse proxy по HTTPS, atop каждые 7 минут
set -e
cd "$(dirname "$0")"
apt-get update
apt-get install -y nginx openssl curl atop openssh-clients

echo "Пароль пользователя user на red2:"
rm -rf /root/pki-in
scp -r -o StrictHostKeyChecking=accept-new user@172.28.9.2:/tmp/pki /root/pki-in

mkdir -p /etc/nginx/ssl /etc/nginx/sites-enabled.d
cp /root/pki-in/red1.crt /root/pki-in/red1.key /etc/nginx/ssl/
chmod 600 /etc/nginx/ssl/red1.key
cp /root/pki-in/ca.crt /etc/pki/ca-trust/source/anchors/ignatov-ca.crt
update-ca-trust
rm -rf /root/pki-in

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

curl -sI https://ignatov.aitu | head -n 1
curl -s -u admin:123 https://ignatov.aitu
echo "red1 готов."
