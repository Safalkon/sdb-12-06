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