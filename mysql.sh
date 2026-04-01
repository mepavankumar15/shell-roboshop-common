#!/bin/bash

source ./common.sh

check_root

dnf install mysql-server -y
VALIDATE $? "MYSQL Server installation"

systemctl enable mysqld
systemctl start mysqld  
VALIDATE $? "Start and enabling system "

mysql_secure_installation --set-root-pass RoboShop@1
VALIDATE $? "Password initiation "

print_total_time