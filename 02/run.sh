#!/bin/bash

set -euo pipefail

SERVICE_NAME="wordpress02"
DB_NAME=$SERVICE_NAME
DB_USERNAME="${SERVICE_NAME}-user"
DB_PASSWORD="${SERVICE_NAME}-pw"

docker network create $SERVICE_NAME
docker volume create $SERVICE_NAME-db
docker volume create $SERVICE_NAME-wordpress


docker run -detached \
  --name $SERVICE_NAME-db \
  --network $SERVICE_NAME \
  -v $SERVICE_NAME-db:/var/lib/mysql \
  -e MYSQL_DATABASE=$DB_NAME \
  -e MYSQL_USER=$DB_USERNAME \
  -e MYSQL_PASSWORD=$DB_PASSWORD \
  -e MYSQL_ROOT_PASSWORD=$DB_PASSWORD \
  mysql:9.7.4.1

docker run -detached \
  --name $SERVICE_NAME \
  --network $SERVICE_NAME \
  -v $SERVICE_NAME-wordpress:/var/www/html \
  --publish 8002:80 \
  -e WORDPRESS_DB_HOST=$SERVICE_NAME-db \
  -e WORDPRESS_DB_USER=$DB_USERNAME \
  -e WORDPRESS_DB_PASSWORD=$DB_PASSWORD \
  -e WORDPRESS_DB_NAME=$DB_NAME \
  wordpress:php8.6
