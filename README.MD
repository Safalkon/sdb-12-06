# Домашнее задание к занятию "`Репликация и масштабирование. Часть 1`" - `Сафронов Алексей`

---


### Задание 1


master-slave - запись происходит на основной сервер master(Добавление,именение,удаление данных), а чтение с сервера slave. Изменения с master автоматически копируются на slave. Простота в настройке. 

master-master - запись данных происходит через балансировку на один из серверов master, а дальше данные автоматически реплицируется на другой master. Сложен в настройке и имеи риск конфликтов данных.


---

### Задание 2

docker-compose

```yml
services:

  master:
    container_name: master
    image: mysql:8.4.7
    restart: always
    environment:
      MYSQL_ROOT_PASSWORD: pass
    ports:
      - "3306:3306"
    volumes:
      - ./master/my.cnf:/etc/mysql/conf.d/my.cnf
      - ./master/start.sql:/docker-entrypoint-initdb.d/start.sql
    networks:
      - mysql_net
  slave1:
    container_name: slave1
    image: mysql:8.4.7
    restart: always
    environment:
      MYSQL_ROOT_PASSWORD: pass
    ports:
      - "3307:3306"
    volumes:
      - ./slave1/my.cnf:/etc/mysql/conf.d/my.cnf
      - ./slave1/start.sql:/docker-entrypoint-initdb.d/start.sql
    networks:
      - mysql_net

networks:
  mysql_net:
    name: mysql_net
```

master

```ini
[mysqld]
server_id=1
log_bin
host-cache-size=0
datadir=/var/lib/mysql
socket=/var/run/mysqld/mysqld.sock
secure-file-priv=/var/lib/mysql-files
user=mysql

pid-file=/var/run/mysqld/mysqld.pid
[client]
socket=/var/run/mysqld/mysqld.sock
```


```sql
CREATE USER 'repl'@'%' IDENTIFIED BY 'pass';
GRANT REPLICATION SLAVE ON *.* TO 'repl'@'%';
FLUSH PRIVILEGES;

CREATE DATABASE IF NOT EXISTS test_repl;
USE test_repl;
CREATE TABLE IF NOT EXISTS test_repl.users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100)
);
INSERT INTO test_repl.users (name) VALUES ('Алиса'), ('Боб'), ('Чарли');
```
![Задание 1](img/1.png)

slave

```ini
[mysqld]
server_id=2
read_only=1
#log_bin
host-cache-size=0
datadir=/var/lib/mysql
socket=/var/run/mysqld/mysqld.sock
secure-file-priv=/var/lib/mysql-files
user=mysql

pid-file=/var/run/mysqld/mysqld.pid
[client]
socket=/var/run/mysqld/mysqld.sock
```


```sql
CHANGE REPLICATION SOURCE TO
SOURCE_HOST='master',
SOURCE_USER='repl',
SOURCE_PASSWORD='pass',
SOURCE_SSL=1;
RELAY_LOG_POS=158;
START REPLICA;

GRANT SELECT, 
    REPLICATION SLAVE, 
    REPLICATION CLIENT, 
    PROCESS, 
    SHUTDOWN, 
    RELOAD, 
    SHOW DATABASES, 
    SHOW VIEW 
    ON *.* TO 'slave'@'%' IDENTIFIED BY 'pass'; 
    FLUSH PRIVILEGES;
```
![Задание 1](img/2-1.png)
![Задание 1](img/2-2.png)


----


### Задание 3


---

[docker-compose.yml](./master-master/docker-compose.yml)

[master1/my.cnf](./master-master/master1/my.cnf)

[master2/my.cnf](./master-master/master2/my.cnf)

[master1/start.sql](./master-master/master1/start.sql)

[master1/start.sql](./master-master/master2/start.sql)

![Задание 3](./img/3-1.png)
![Задание 3](./img/3-2.png)
![Задание 3](./img/4.png)