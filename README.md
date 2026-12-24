# Laravel Setup with Apache, Nginx, PHP-FPM & MariaDB

A reproducible AWS EC2 deployment setup for running a Laravel application with **Apache HTTP Server, Nginx, PHP-FPM, MariaDB, and Composer**.

The project automates the installation and configuration of the required services and provides separate configurations for Apache and Nginx.

---

## Architecture

```text
                         Internet
                            |
                     AWS EC2 Instance
                            |
              +-------------+-------------+
              |                           |
        Apache :8081                Nginx :8082
              |                           |
              +-------------+-------------+
                            |
                   /var/www/laravel/public
                            |
                         PHP-FPM
                            |
                         Laravel
                            |
                         MariaDB
```

### Ports

| Service | Port |
|---|---:|
| SSH | 22 |
| Apache | 8081 |
| Nginx | 8082 |
| MariaDB | 3306 |

> MariaDB is configured for local application access and should not be exposed publicly unless there is a specific requirement.

---

# Project Structure

```text
Laravel-Setup-apache-nginx/
│
├── .gitignore
│
├── apache/
│   └── laravel.conf
│
├── nginx/
│   └── laravel.conf
│
├── cloud-shell/
│   └── create-ec2.sh
│
└── scripts/
    ├── 01-install-packages.sh
    ├── 02-install-composer.sh
    ├── 03-install-laravel.sh
    ├── 04-create-database.sh
    ├── 05-configure-apache.sh
    ├── 06-configure-nginx.sh
    ├── 07-configure-laravel.sh
    └── 08-verify.sh
```

---

# Technologies Used

- AWS EC2
- Ubuntu 24.04
- Apache HTTP Server
- Nginx
- PHP 8.3
- PHP-FPM
- MariaDB
- Composer
- Laravel
- Bash
- AWS CloudShell

---

# Deployment Flow

```text
AWS CloudShell
      |
      | create EC2
      v
AWS EC2 Ubuntu
      |
      +--> Install Apache
      |
      +--> Install Nginx
      |
      +--> Install PHP + PHP-FPM
      |
      +--> Install MariaDB
      |
      +--> Install Composer
      |
      +--> Install Laravel
      |
      +--> Create Laravel database
      |
      +--> Configure Apache :8081
      |
      +--> Configure Nginx :8082
      |
      +--> Configure Laravel .env
      |
      +--> Verify services
      |
      v
Laravel Application
```

---

# 1. Clone the Repository

Connect to the EC2 instance and clone the repository:

```bash
cd /var/www
git clone https://github.com/Aditi06-Mishra/Laravel-Setup-apache-nginx.git
cd Laravel-Setup-apache-nginx
```

Make the scripts executable:

```bash
chmod +x scripts/*.sh
chmod +x cloud-shell/create-ec2.sh
```

---

# 2. AWS EC2 Creation

The EC2 creation script is located at:

```text
cloud-shell/create-ec2.sh
```

Run it from AWS CloudShell:

```bash
cd Laravel-Setup-apache-nginx
./cloud-shell/create-ec2.sh
```

The script creates/configures:

- Ubuntu EC2 instance
- Security group
- SSH access
- Apache port
- Nginx port
- Required networking configuration

The script also prints the instance public IP and SSH command.

---

# 3. Install Required Packages

Run:

```bash
./scripts/01-install-packages.sh
```

This installs:

- Apache
- Nginx
- MariaDB
- PHP 8.3
- PHP CLI
- PHP-FPM
- PHP MySQL extension
- PHP XML
- PHP MBString
- PHP ZIP
- PHP BCMath
- PHP Intl
- Git
- Curl
- Unzip

---

# 4. Install Composer

Run:

```bash
./scripts/02-install-composer.sh
```

Verify:

```bash
composer --version
```

---

# 5. Install Laravel

Run:

```bash
./scripts/03-install-laravel.sh
```

The Laravel application is installed under:

```text
/var/www/laravel
```

The application directory is configured for the `www-data` user.

---

# 6. Create MariaDB Database

Set the database password before running the database script:

```bash
export DB_PASSWORD='YOUR_SECURE_DATABASE_PASSWORD'
```

Then run:

```bash
./scripts/04-create-database.sh
```

The application database configuration uses:

```text
Database: laravel
User: laravel_user
Host: 127.0.0.1
Port: 3306
```

Do **not** commit the database password to GitHub.

---

# 7. Configure Apache

Run:

```bash
./scripts/05-configure-apache.sh
```

Apache is configured to:

```text
Port: 8081
DocumentRoot: /var/www/laravel/public
ServerName: laravel-apache.com
```

Laravel's `public` directory is used as the Apache document root.

Apache configuration testing:

```bash
sudo apache2ctl configtest
```

Expected:

```text
Syntax OK
```

---

# 8. Configure Nginx

Run:

```bash
./scripts/06-configure-nginx.sh
```

Nginx is configured to:

```text
Port: 8082
Root: /var/www/laravel/public
Server name: laravel-nginx.com
```

Nginx uses PHP-FPM through:

```text
/run/php/php8.3-fpm.sock
```

Test the configuration:

```bash
sudo nginx -t
```

Expected:

```text
syntax is ok
test is successful
```

---

# 9. Configure Laravel

Run:

```bash
./scripts/07-configure-laravel.sh
```

The Laravel `.env` file should contain the appropriate database configuration:

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=laravel
DB_USERNAME=laravel_user
DB_PASSWORD=YOUR_SECURE_DATABASE_PASSWORD

SESSION_DRIVER=file
CACHE_STORE=file
```

Generate/refresh the Laravel application key:

```bash
sudo -u www-data php artisan key:generate --force
```

Clear cached configuration:

```bash
sudo -u www-data php artisan config:clear
```

Clear application cache:

```bash
sudo -u www-data php artisan cache:clear
```

---

# 10. Verify the Deployment

Run:

```bash
./scripts/08-verify.sh
```

The verification script checks:

- Laravel installation
- PHP
- PHP-FPM
- Apache
- Nginx
- MariaDB
- Listening ports
- Apache configuration
- Nginx configuration

---

# 11. Test Apache

Apache runs on port `8081`.

Local test:

```bash
curl -I http://127.0.0.1:8081
```

Expected:

```text
HTTP/1.1 200 OK
```

Public-IP test:

```bash
curl -I http://YOUR_EC2_PUBLIC_IP:8081
```

Expected:

```text
HTTP/1.1 200 OK
```

---

# 12. Test Nginx

Nginx runs on port `8082`.

Local test:

```bash
curl -I http://127.0.0.1:8082
```

Expected:

```text
HTTP/1.1 200 OK
```

Public-IP test:

```bash
curl -I http://YOUR_EC2_PUBLIC_IP:8082
```

Expected:

```text
HTTP/1.1 200 OK
```

---

# 13. Application Testing

The Laravel application can be accessed through:

```text
http://YOUR_EC2_PUBLIC_IP:8081
```

Apache:

```text
http://YOUR_EC2_PUBLIC_IP:8081
```

Nginx:

```text
http://YOUR_EC2_PUBLIC_IP:8082
```

Both web servers serve the same Laravel application from:

```text
/var/www/laravel/public
```

---

# 14. Useful Verification Commands

### Check Apache

```bash
sudo systemctl status apache2
```

### Check Nginx

```bash
sudo systemctl status nginx
```

### Check PHP-FPM

```bash
sudo systemctl status php8.3-fpm
```

### Check MariaDB

```bash
sudo systemctl status mariadb
```

### Check listening ports

```bash
sudo ss -lntp
```

Expected application ports:

```text
*:8081
*:8082
```

### Check Apache configuration

```bash
sudo apache2ctl configtest
```

### Check Nginx configuration

```bash
sudo nginx -t
```

---

# 15. Database Verification

Test the Laravel database user:

```bash
mysql -u laravel_user -p -h 127.0.0.1 -D laravel
```

You can also verify the connection with:

```bash
mysql -u laravel_user -p -h 127.0.0.1 -D laravel \
-e "SELECT DATABASE(), USER();"
```

Expected database:

```text
laravel
```

---

# 16. Security Notes

Never commit sensitive information such as:

```text
.env
*.pem
*.key
database passwords
API keys
AWS credentials
```

The repository contains a `.gitignore` file to help prevent accidental commits.

Example:

```gitignore
*.pem
*.key
.env
.env.*
!.env.example
/vendor/
/node_modules/
storage/*.key
.DS_Store
```

For production deployments, additional security hardening should be implemented, including:

- HTTPS
- Proper domain configuration
- Restricted SSH access
- Firewall/security-group hardening
- Regular OS updates
- Database security
- Application secrets management
- Backups
- Monitoring and logging

---

# 17. Current Deployment Status

The following components have been successfully tested:

- [x] AWS EC2 creation
- [x] Ubuntu EC2 setup
- [x] Apache installation
- [x] Nginx installation
- [x] PHP installation
- [x] PHP-FPM configuration
- [x] Composer installation
- [x] Laravel installation
- [x] MariaDB installation
- [x] Laravel database configuration
- [x] Apache configuration
- [x] Nginx configuration
- [x] Apache local HTTP testing
- [x] Nginx local HTTP testing
- [x] Apache public HTTP testing
- [x] Final Laravel application testing
- [x] End-to-end Laravel deployment
- [ ] DNS configuration

### DNS Status

DNS has intentionally **not** been configured in this deployment.

The application is currently accessed using the EC2 public IP and ports:

```text
http://YOUR_EC2_PUBLIC_IP:8081
http://YOUR_EC2_PUBLIC_IP:8082
```

---

# 18. Troubleshooting

### Apache returns HTTP 500

Check Laravel logs:

```bash
sudo tail -n 50 /var/www/laravel/storage/logs/laravel.log
```

Check Laravel configuration:

```bash
grep -E '^(DB_CONNECTION|DB_HOST|DB_PORT|DB_DATABASE|DB_USERNAME|SESSION_DRIVER|CACHE_STORE)=' \
/var/www/laravel/.env
```

Clear configuration:

```bash
sudo -u www-data php artisan config:clear
```

Clear application cache:

```bash
sudo -u www-data php artisan cache:clear
```

---

### Nginx returns 502

Check PHP-FPM:

```bash
sudo systemctl status php8.3-fpm
```

Check the PHP-FPM socket:

```bash
ls -l /run/php/php8.3-fpm.sock
```

Check Nginx:

```bash
sudo nginx -t
```

---

### Check Laravel permissions

```bash
sudo chown -R www-data:www-data /var/www/laravel
```

```bash
sudo chmod -R 775 /var/www/laravel/storage
sudo chmod -R 775 /var/www/laravel/bootstrap/cache
```

---

# 19. Project Objective

The objective of this project is to demonstrate a reproducible Laravel deployment on AWS EC2 using two web servers:

```text
                    Laravel
                       |
                 PHP-FPM 8.3
                  /       \
                 /         \
            Apache        Nginx
             :8081         :8082
```

Both Apache and Nginx successfully serve the same Laravel application.

---


GitHub:

```text
https://github.com/Aditi06-Mishra
```
