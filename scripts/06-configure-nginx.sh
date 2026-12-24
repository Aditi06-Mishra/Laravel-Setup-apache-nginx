#!/bin/bash

set -e

NGINX_PORT="8082"
LARAVEL_ROOT="/var/www/laravel/public"
SERVER_NAME="laravel-nginx.com"

echo "Configuring Nginx..."

sudo tee /etc/nginx/sites-available/laravel > /dev/null <<EOF
server {
    listen ${NGINX_PORT};
    listen [::]:${NGINX_PORT};

    server_name ${SERVER_NAME};

    root ${LARAVEL_ROOT};
    index index.php index.html;

    location / {
        try_files \$uri \$uri/ /index.php?\$query_string;
    }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php8.3-fpm.sock;
    }

    location ~ /\.ht {
        deny all;
    }

    access_log /var/log/nginx/laravel-access.log;
    error_log /var/log/nginx/laravel-error.log;
}
EOF

sudo rm -f /etc/nginx/sites-enabled/default

sudo ln -sf \
    /etc/nginx/sites-available/laravel \
    /etc/nginx/sites-enabled/laravel

sudo nginx -t

sudo systemctl enable nginx
sudo systemctl restart nginx

echo "Nginx configured successfully."
echo "Nginx port: ${NGINX_PORT}"
echo "Laravel document root: ${LARAVEL_ROOT}"
