#!/bin/bash
set -e

echo "=== WordPress Container Starting ==="

WORDPRESS_DB_PASSWORD=$(cat /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(sed -n '1p' /run/secrets/credentials)
WP_USER_PASSWORD=$(sed -n '2p' /run/secrets/credentials)

echo "Waiting for MariaDB to be ready..."
MAX_TRIES=30
COUNT=0

while ! nc -z mariadb 3306; do
    COUNT=$((COUNT + 1))
    if [ $COUNT -ge $MAX_TRIES ]; then
        echo "ERROR: MariaDB did not become ready in time!"
        exit 1
    fi
    echo "Database not ready, waiting... (attempt $COUNT/$MAX_TRIES)"
    sleep 2
done

echo "MariaDB connection established!"
sleep 3

cd /var/www/html

if [ ! -f wp-config.php ]; then
    echo "Downloading WordPress..."
    wp core download --allow-root
    
    echo "Creating wp-config.php..."
    wp config create \
        --dbname="${WORDPRESS_DB_NAME}" \
        --dbuser="${WORDPRESS_DB_USER}" \
        --dbpass="${WORDPRESS_DB_PASSWORD}" \
        --dbhost="${WORDPRESS_DB_HOST}" \
        --allow-root
    
    echo "Installing WordPress..."
    wp core install \
        --url="https://amezioun.42.fr" \
        --title="Inception" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="admin@example.com" \
        --skip-email \
        --allow-root
    
    echo "Creating additional user..."
    wp user create \
        "${WP_USER}" \
        "user@example.com" \
        --role=editor \
        --user_pass="${WP_USER_PASSWORD}" \
        --allow-root
    
    echo "WordPress setup complete!"
else
    echo "WordPress already configured, checking if installed..."
    
    if ! wp core is-installed --allow-root 2>/dev/null; then
        echo "WordPress files exist but not installed in database, installing..."
        wp core install \
            --url="https://amezioun.42.fr" \
            --title="Inception" \
            --admin_user="${WP_ADMIN_USER}" \
            --admin_password="${WP_ADMIN_PASSWORD}" \
            --admin_email="admin@example.com" \
            --skip-email \
            --allow-root
        
        echo "Creating additional user..."
        wp user create \
            "${WP_USER}" \
            "user@example.com" \
            --role=editor \
            --user_pass="${WP_USER_PASSWORD}" \
            --allow-root 2>/dev/null || echo "User already exists"
    fi
fi

echo "Setting permissions..."
chown -R www-data:www-data /var/www/html
find /var/www/html -type d -exec chmod 755 {} \;
find /var/www/html -type f -exec chmod 644 {} \;

echo "All setup complete!"
echo "=== Starting PHP-FPM ==="
exec /usr/sbin/php-fpm81 -F