#!/bin/bash

source ./common.sh


check_root

cp mongo.repo /etc/yum.repos.d/mongo.repo
VALIDATE $? "Coping Mongo Repo"

dnf install mongodb-org -y &>>$LOGS_FILE
VALIDATE $? "Installing MongoDB Server"

systemctl enable mongod  &>>$LOGS_FILE
VALIDATE $? "Enable Mongodb"

systemctl start mongod  &>>$LOGS_FILE
VALIDATE $? "Starting Mongodb"

sed -i 's/127.0.0.1/0.0.0.0/g' /etc/mongod.conf &>>$LOGS_FILE
VALIDATE $? "the configuration for Remote connections" 

systemctl restart mongod  &>>$LOGS_FILE
VALIDATE $? "restarting Mongodb"

print_total_time