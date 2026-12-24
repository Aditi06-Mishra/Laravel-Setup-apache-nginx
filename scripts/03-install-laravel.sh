#!/bin/bash

set -e

LARAVEL_DIR="/var/www/laravel"

echo "Installing Laravel..."

sudo mkdir -p "$LARAVEL_DIR"

sudo chown -R "$USER":"$USER" "$LARAVEL_DIR"

composer create-project laravel/laravel "$LARAVEL_DIR"

sudo chown -R www-data:www-data "$LARAVEL_DIR"

sudo find "$LARAVEL_DIR" -type d -exec chmod 755 {} \;
sudo find "$LARAVEL_DIR" -type f -exec chmod 644 {} \;

sudo chmod -R 775 "$LARAVEL_DIR/storage"
sudo chmod -R 775 "$LARAVEL_DIR/bootstrap/cache"

echo "Laravel installed successfully at:"
echo "$LARAVEL_DIR"
