# Экзамен: Apache + CA, Nginx reverse proxy, atop (Альт Сервер 10.4)

red1 (без графики) 172.28.1.1, red2 (с графикой) 172.28.1.2. https://max33.aitu, admin / 123.

Обе машины, под su -:

    apt-get update && apt-get install -y git
    git clone https://github.com/Spirittt67/pm03
    cd pm03

Сеть: `bash net.sh 1` / `bash net.sh 2` (дома `net-home.sh`), затем reboot.
Потом на red2: `cd pm03 && bash srv-2.sh`, после него на red1: `cd pm03 && bash srv-1.sh`.
