#!/bin/bash

set -e

echo "Installing Composer..."

EXPECTED_CHECKSUM="$(curl -s https://composer.github.io/installer.sig)"
php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"

ACTUAL_CHECKSUM="$(php -r "echo hash_file('sha384', 'composer-setup.php');")"

if [ "$EXPECTED_CHECKSUM" != "$ACTUAL_CHECKSUM" ]; then
    echo "ERROR: Composer installer checksum verification failed."
    rm -f composer-setup.php
    exit 1
fi

sudo php composer-setup.php \
    --install-dir=/usr/local/bin \
    --filename=composer

rm -f composer-setup.php

echo "Composer installed successfully."
composer --version
