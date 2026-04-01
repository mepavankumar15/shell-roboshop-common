#!/bin/bash

USER_ID=$(id -u)
LOGS_FOLDER="/var/log/shell-roboshop"
LOGS_FILE="$LOGS_FOLDER/$0.log"
START_TIME= $(date +%s)
R='\e[31m'
G='\e[32m'
Y='\e[33m'
B='\e[34m'
N='\e[0m'
SCRIPT_DIR=$PWD
MONGODB_HOST=mongodb.avyunan.fun
MYSQL_HOST=mysql.avyunan.fun

echo "Script started executing at : $(date)" | tee -a $LOGS_FILE

mkdir -p $LOGS_FOLDER

check_root(){
    if [ $USER_ID -ne 0 ]; then
        echo -e " $R it is not a root user $N" | tee -a $LOGS_FILE
        exit 1
    fi 
}



VALIDATE() {
    if [ $1 -eq 0 ]; then
        echo -e "$(date "+%Y-%m-%d %H:%M:%S") | $2 .. is $G SUCCESS $N" | tee -a $LOGS_FILE
    else
        echo -e "$(date "+%Y-%m-%d %H:%M:%S") | $2 .. is $R FAILURE $N" | tee -a $LOGS_FILE
        exit 1
    fi
}

nodejs_setup() {
    dnf module disable nodejs -y &>>$LOGS_FILE
    VALIDATE $? "Disabling NodeJS Default version"

    dnf module enable nodejs:20 -y &>>$LOGS_FILE
    VALIDATE $? "Enabling NodeJS 20"

    dnf install nodejs -y &>>$LOGS_FILE
    VALIDATE $? "Install NodeJS"

    npm install  &>>$LOGS_FILE
    VALIDATE $? "Installing dependencies"
}

app_setup() {
    id roboshop &>>$LOGS_FILE
    if [ $? -ne 0 ]; then
        useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>$LOGS_FILE
        VALIDATE $? "Creating system user"
    else
        echo -e "Roboshop user already exist ... $Y SKIPPING $N"
    fi

    mkdir -p /app 
    VALIDATE $? "Creating app directory"

    curl -o /tmp/$app_name.zip https://roboshop-artifacts.s3.amazonaws.com/$app_name-v3.zip  &>>$LOGS_FILE
    VALIDATE $? "Downloading $app_name code"

    cd /app
    VALIDATE $? "Moving to app directory"

    rm -rf /app/*
    VALIDATE $? "Removing existing code"

    unzip /tmp/$app_name.zip &>>$LOGS_FILE
    VALIDATE $? "Unzip $app_name code"
}

java_setup() {
    dnf install maven -y &>> $LOGS_FILE
    VALIDATE $? "Maven Installation "

    cd /app
    mvn clean package 
    VALIDATE $? "cleaning maven"

    mv target/shipping-1.0.jar shipping.jar 
    VALIDATE $? "dependencies download"
    
}

python_setup(){
    dnf install python3 gcc python3-devel -y &>> $LOGS_FILE
    VALIDATE $? "python with gcc Installation "

    cd /app
    pip3 install -r requirements.txt &>>$LOGS_FILE
    VALIDATE $? "dependencies download"
}

system_setup() {
    cp $SCRIPT_DIR/$app_name.service /etc/systemd/system/$app_name.service
    VALIDATE $? "Created systemctl service"

    systemctl daemon-reload
    systemctl enable $app_name  &>>$LOGS_FILE
    systemctl start $app_name
    VALIDATE $? "Starting and enabling $app_name"
}

system_restart() {
    systemctl restart $app_name
    VALIDATE $? "Restarting $app_name"
}

print_total_time(){
    END_TIME=$(date +%s)
    TOTAL_TIME=$($END_TIME - $START_TIME)
    echo "total time is $TOTAL_TIME seconds $N" | tee -a $LOGS_FILE
}