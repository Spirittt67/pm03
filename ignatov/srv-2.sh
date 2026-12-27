#!/bin/bash
# red2 под root: центр сертификации, сертификаты для обоих серверов, Apache с HTTPS и паролем
set -e
cd "$(dirname "$0")"
REPO="$PWD"
apt-get update
apt-get install -y apache2 apache2-mod_ssl openssl curl

mkdir -p /root/pki && chmod 700 /root/pki
cp conf/ca.cnf conf/red1.ext conf/red2.ext /root/pki/
cd /root/pki
if [ ! -f ca.crt ]; then
  openssl req -x509 -newkey rsa:2048 -nodes -sha256 -days 825 -config ca.cnf -keyout ca.key -out ca.crt
fi
for h in red1 red2; do
  openssl req -newkey rsa:2048 -nodes -subj "/CN=$h.ignatov.aitu" -keyout $h.key -out $h.csr
  openssl x509 -req -sha256 -days 365 -in $h.csr -CA ca.crt -CAkey ca.key -CAcreateserial -extfile $h.ext -out $h.crt
  openssl verify -CAfile ca.crt $h.crt
done

cp ca.crt /etc/pki/ca-trust/source/anchors/ignatov-ca.crt
update-ca-trust

mkdir -p /etc/httpd2/conf/pki /var/www/html
cp red2.crt red2.key /etc/httpd2/conf/pki/
chmod 600 /etc/httpd2/conf/pki/red2.key

cd "$REPO"
cp conf/index.html /var/www/html/index.html
printf 'admin:%s\n' "$(openssl passwd -apr1 123)" > /etc/httpd2/conf/htpasswd
chmod 644 /etc/httpd2/conf/htpasswd
cp conf/apache-red2.conf /etc/httpd2/conf/sites-available/red2.conf

for m in authn_core authz_core ssl auth_basic authn_file authz_user; do a2enmod $m || true; done
a2enport https
a2ensite red2
systemctl disable --now nginx 2>/dev/null || true
systemctl enable httpd2
systemctl restart httpd2

rm -rf /tmp/pki && mkdir -m 700 /tmp/pki
cp /root/pki/ca.crt /root/pki/red1.crt /root/pki/red1.key /tmp/pki/
chown -R user: /tmp/pki

curl -sI https://red2.ignatov.aitu | head -n 1
curl -s -u admin:123 https://red2.ignatov.aitu
echo "red2 готов. Теперь на red1: bash srv-1.sh"
