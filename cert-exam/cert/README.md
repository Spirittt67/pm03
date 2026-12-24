# Экзамен: Apache + CA, Nginx reverse proxy с паролем, atop (Альт Сервер 10.4)

srv-1 (без графики): 172.28.1.1, прокси. srv-2 (с графикой): 172.28.1.2, Apache и CA.
Сайт https://max33.aitu, логин admin, пароль 123. Внутренний интерфейс enp6s19.

## 1. Обе машины
    su -
    apt-get update && apt-get install -y git
    git clone https://github.com/Spirittt67/pm02
    cd pm02/cert

srv-1: `bash net.sh 1`   srv-2: `bash net.sh 2`   затем на обеих `reboot`.

## 2. srv-2
    su -
    cd pm02/cert
    bash srv-2.sh

## 3. srv-1
    su -
    cd pm02/cert
    bash srv-1.sh

## Проверка (srv-1)
    curl -I https://max33.aitu                 # 401: просит пароль, сертификат принят
    curl -u admin:123 https://max33.aitu       # страница Apache
    systemctl status atop-7min
    ps aux | grep '[a]top -w'                  # в конце 420 (секунд)
    atop -r /var/log/atop/atop-7min.log
