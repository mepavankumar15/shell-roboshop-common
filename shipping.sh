#!/bin/bash

source ./common.sh

app_name=shipping

check_root
app_setup
java_setup
system_setup

mysql -h $MYSQL_HOST -uroot -pRoboShop@1 -e 'use cities'
if [ $? -ne 0 ]; then
    mysql -h $MYSQL_HOST -uroot -pRoboShop@1 < /app/db/schema.sql
    mysql -h $MYSQL_HOST -uroot -pRoboShop@1 < /app/db/app-user.sql 
    mysql -h $MYSQL_HOST -uroot -pRoboShop@1 < /app/db/master-data.sql
    VALIDATE $? "Loading data into mysql"
else
    echo -e "data is already loaded ... $Y SKIPPING $N"
fi

system_restart
print_total_time