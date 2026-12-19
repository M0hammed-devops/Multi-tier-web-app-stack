#!/bin/bash
echo "mysql.sh placeholder: nothing installed yet"
dnf install epel-release -y
        dnf install mariadb-server -y
        dnf install git -y

        systemctl start mariadb
        systemctl enable mariadb
        cd /tmp/
        git clone -b main https://github.com/hkhcoder/vprofile-project.git
        mysqladmin -u root password "512227"
        mysql -u root -p"512227" -e "DELETE FROM mysql.user WHERE User='root' AND Host NOT IN ('localhost', '127.0.0.1', '::1')"
        mysql -u root -p"512227" -e "DELETE FROM mysql.user WHERE User=''"
        mysql -u root -p"512227" -e "DELETE FROM mysql.db WHERE Db='test' OR Db='test\_%'"
        mysql -u root -p"512227" -e "FLUSH PRIVILEGES"
        mysql -u root -p"512227" -e "create database accounts"
        mysql -u root -p"512227" -e "grant all privileges on accounts.* TO 'admin'@'localhost' identified by '512227'"
        mysql -u root -p"512227" -e "grant all privileges on accounts.* TO 'admin'@'%' identified by '512227'"
        mysql -u root -p"512227" accounts < /tmp/vprofile-project/src/main/resources/db_backup.sql
        mysql -u root -p"512227" -e "FLUSH PRIVILEGES"

        # Restart mariadb-server
        systemctl restart mariadb