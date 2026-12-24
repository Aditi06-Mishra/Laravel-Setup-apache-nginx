#!/bin/bash

set -e

APACHE_PORT="8081"
LARAVEL_ROOT="/var/www/laravel/public"
SERVER_NAME="laravel-apache.com"

echo "Configuring Apache..."

sudo sed -i "s/^Listen 80$/Listen ${APACHE_PORT}/" /etc/apache2/ports.conf

sudo sed -i "s/<VirtualHost \*:80>/<VirtualHost *:${APACHE_PORT}>/" \
    /etc/apache2/sites-available/000-default.conf

sudo tee /etc/apache2/sites-available/laravel.conf > /dev/null <<EOF
<VirtualHost *:${APACHE_PORT}>
    ServerName ${SERVER_NAME}
    DocumentRoot ${LARAVEL_ROOT}

    <Directory ${LARAVEL_ROOT}>
        AllowOverride All
        Require all granted
        Options Indexes FollowSymLinks
    </Directory>

    DirectoryIndex index.php index.html

    ErrorLog \${APACHE_LOG_DIR}/laravel-error.log
    CustomLog \${APACHE_LOG_DIR}/laravel-access.log combined
</VirtualHost>
EOF

sudo a2enmod rewrite
sudo a2enmod proxy_fcgi setenvif
sudo a2enconf php8.3-fpm
sudo a2dissite 000-default.conf
sudo a2ensite laravel.conf

sudo apache2ctl configtest

sudo systemctl restart apache2

echo "Apache configured successfully."
echo "Apache port: ${APACHE_PORT}"
echo "Laravel document root: ${LARAVEL_ROOT}"
