#!/bin/bash

set -e

echo "Waiting for MariaDB to be ready..."
MAX_TRIES=30
COUNT=0

while ! nc -z mariadb 3306; do
    COUNT=$((COUNT + 1))
    if [ $COUNT -ge $MAX_TRIES ]; then
        echo "ERROR: MariaDB did not become ready in time!"
        echo "Checking if MariaDB container is running..."
        exit 1
    fi
    echo "Database not ready, waiting... (attempt $COUNT/$MAX_TRIES)"
    sleep 2
done

echo "MariaDB connection established!"

sleep 3

cd /var/www/html

chown -R www-data:www-data /var/www/html

if [ ! -f wp-config.php ]; then
    echo "Downloading WordPress..."
    wp core download --allow-root
    
    echo "Creating wp-config.php..."
    wp config create \
        --dbname=${WORDPRESS_DB_NAME} \
        --dbuser=${WORDPRESS_DB_USER} \
        --dbpass=${WORDPRESS_DB_PASSWORD} \
        --dbhost=${WORDPRESS_DB_HOST} \
        --allow-root
    
    echo "Installing WordPress..."
    wp core install \
        --url="https://amezioun.42.fr" \
        --title="Inception" \
        --admin_user=${WP_ADMIN_USER} \
        --admin_password=${WP_ADMIN_PASSWORD} \
        --admin_email="admin@localhost" \
        --allow-root
    
    echo "Creating additional user..."
    wp user create \
        ${WP_USER} \
        "user@localhost" \
        --role=editor \
        --user_pass=${WP_USER_PASSWORD} \
        --allow-root
    
    echo "WordPress setup complete!"
else
    echo "WordPress already configured!"
fi

chown -R www-data:www-data /var/www/html
chmod -R 755 /var/www/html

echo "Starting PHP-FPM..."
exec /usr/sbin/php-fpm81 -F