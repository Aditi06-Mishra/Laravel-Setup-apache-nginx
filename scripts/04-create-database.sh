#!/bin/bash

set -e

DB_NAME="laravel"
DB_USER="laravel_user"

if [ -z "${DB_PASSWORD:-}" ]; then
    echo "ERROR: DB_PASSWORD environment variable is not set."
    echo "Example:"
    echo 'export DB_PASSWORD="your-secure-password"'
    exit 1
fi

echo "Starting MariaDB..."

sudo systemctl enable mariadb
sudo systemctl start mariadb

echo "Creating Laravel database..."

sudo mariadb <<EOF2
CREATE DATABASE IF NOT EXISTS ${DB_NAME};

CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost'
IDENTIFIED BY '${DB_PASSWORD}';

ALTER USER '${DB_USER}'@'localhost'
IDENTIFIED BY '${DB_PASSWORD}';

GRANT ALL PRIVILEGES ON ${DB_NAME}.*
TO '${DB_USER}'@'localhost';

FLUSH PRIVILEGES;
EOF2

echo "Laravel database configured successfully."

echo "Database: ${DB_NAME}"
echo "User: ${DB_USER}"
