#!/bin/bash

set -e

LARAVEL_DIR="/var/www/laravel"

echo "Configuring Laravel..."

cd "$LARAVEL_DIR"

if [ ! -f .env ]; then
    sudo -u www-data cp .env.example .env
fi

sudo -u www-data php artisan key:generate --force

sudo -u www-data php artisan config:clear
sudo -u www-data php artisan cache:clear

sudo chown -R www-data:www-data "$LARAVEL_DIR"

sudo chmod -R 775 "$LARAVEL_DIR/storage"
sudo chmod -R 775 "$LARAVEL_DIR/bootstrap/cache"

echo "Laravel configuration completed."
echo "Laravel directory: $LARAVEL_DIR"
