#!/bin/bash

set -e

LARAVEL_DIR="/var/www/laravel"
DB_NAME="${DB_NAME:-laravel}"
DB_USER="${DB_USER:-laravel_user}"

if [ -z "${DB_PASSWORD:-}" ]; then
    echo "ERROR: DB_PASSWORD environment variable is not set."
    echo 'Example: export DB_PASSWORD="your-secure-password"'
    exit 1
fi

echo "Configuring Laravel..."

cd "$LARAVEL_DIR"

if [ ! -f .env ]; then
    sudo -u www-data cp .env.example .env
fi

sudo -u www-data php artisan key:generate --force

sudo sed -i \
    -e "s/^DB_CONNECTION=.*/DB_CONNECTION=mysql/" \
    -e "s/^DB_HOST=.*/DB_HOST=127.0.0.1/" \
    -e "s/^DB_PORT=.*/DB_PORT=3306/" \
    -e "s/^DB_DATABASE=.*/DB_DATABASE=${DB_NAME}/" \
    -e "s/^DB_USERNAME=.*/DB_USERNAME=${DB_USER}/" \
    -e "s/^DB_PASSWORD=.*/DB_PASSWORD=\"${DB_PASSWORD}\"/" \
    "$LARAVEL_DIR/.env"

sudo -u www-data php artisan config:clear
sudo -u www-data php artisan cache:clear

sudo chown -R www-data:www-data "$LARAVEL_DIR"

sudo chmod -R 775 "$LARAVEL_DIR/storage"
sudo chmod -R 775 "$LARAVEL_DIR/bootstrap/cache"

echo "Laravel configuration completed."
echo "Database: ${DB_NAME}"
echo "Database user: ${DB_USER}"
echo "Laravel directory: ${LARAVEL_DIR}"
