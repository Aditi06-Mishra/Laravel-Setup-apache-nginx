#!/bin/bash

set -e

echo "======================================"
echo " Laravel Deployment Verification"
echo "======================================"

echo
echo "1. Checking Laravel..."
if [ -f /var/www/laravel/artisan ]; then
    echo "OK: Laravel found at /var/www/laravel"
else
    echo "ERROR: Laravel not found."
    exit 1
fi

echo
echo "2. Checking PHP..."
php -v | head -n 1

echo
echo "3. Checking PHP-FPM..."
if systemctl is-active --quiet php8.3-fpm; then
    echo "OK: PHP-FPM is running"
else
    echo "ERROR: PHP-FPM is not running"
    exit 1
fi

echo
echo "4. Checking Apache..."
if systemctl is-active --quiet apache2; then
    echo "OK: Apache is running"
else
    echo "ERROR: Apache is not running"
    exit 1
fi

echo
echo "5. Checking Nginx..."
if systemctl is-active --quiet nginx; then
    echo "OK: Nginx is running"
else
    echo "ERROR: Nginx is not running"
    exit 1
fi

echo
echo "6. Checking MariaDB..."
if systemctl is-active --quiet mariadb; then
    echo "OK: MariaDB is running"
else
    echo "ERROR: MariaDB is not running"
    exit 1
fi

echo
echo "7. Checking listening ports..."
sudo ss -lntp | grep -E ':8081|:8082' || true

echo
echo "8. Checking Apache configuration..."
sudo apache2ctl configtest

echo
echo "9. Checking Nginx configuration..."
sudo nginx -t

echo
echo "======================================"
echo " Verification completed"
echo "======================================"
