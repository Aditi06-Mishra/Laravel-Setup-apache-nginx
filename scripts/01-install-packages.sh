#!/bin/bash

set -e

echo "Updating package lists..."
sudo apt update

echo "Installing required packages..."

sudo apt install -y \
    apache2 \
    nginx \
    mariadb-server \
    php8.3 \
    php8.3-cli \
    php8.3-fpm \
    php8.3-mysql \
    php8.3-curl \
    php8.3-mbstring \
    php8.3-xml \
    php8.3-zip \
    php8.3-bcmath \
    php8.3-intl \
    unzip \
    curl \
    git

echo "All required packages installed successfully."
