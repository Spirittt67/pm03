#!/bin/bash
# srv-2 под root: Apache, страница, центр сертификации, сертификат сайта
set -e
cd "$(dirname "$0")"
apt-get update
apt-get install -y apache2 openssl

mkdir -p /var/www/html
cp conf/index.html /var/www/html/index.html
systemctl disable --now nginx 2>/dev/null || true
systemctl enable httpd2
systemctl restart httpd2

mkdir -p /root/pki && chmod 700 /root/pki
cp conf/ca.cnf conf/server.ext /root/pki/
cd /root/pki
if [ ! -f ca.crt ]; then
  openssl req -x509 -newkey rsa:2048 -nodes -sha256 -days 825 -config ca.cnf -keyout ca.key -out ca.crt
fi
openssl req -newkey rsa:2048 -nodes -subj "/CN=max33.aitu" -keyout server.key -out server.csr
openssl x509 -req -sha256 -days 365 -in server.csr -CA ca.crt -CAkey ca.key -CAcreateserial -extfile server.ext -out server.crt
openssl verify -CAfile ca.crt server.crt

cp ca.crt /etc/pki/ca-trust/source/anchors/max33-ca.crt
update-ca-trust

rm -rf /tmp/pki && mkdir -m 700 /tmp/pki
cp ca.crt server.crt server.key /tmp/pki/
chown -R user: /tmp/pki

curl -s http://localhost
echo "srv-2 готов. Теперь на srv-1: bash srv-1.sh"
