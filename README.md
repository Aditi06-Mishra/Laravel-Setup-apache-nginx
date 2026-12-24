# Laravel Setup with Apache, Nginx, PHP-FPM & MariaDB

A reproducible AWS EC2 deployment project for installing and configuring a Laravel application with **Apache HTTP Server, Nginx, PHP-FPM, MariaDB, and Composer**.

This project is designed to make the Laravel deployment process repeatable using Bash scripts.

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

> MariaDB is intended for local application access and should not be exposed publicly unless specifically required.

---

# Technologies Used

- AWS EC2
- AWS CloudShell
- Ubuntu 24.04
- Apache HTTP Server
- Nginx
- PHP 8.3
- PHP-FPM
- MariaDB
- Composer
- Laravel
- Bash
- Git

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

# Deployment Overview

This project uses **two environments** during deployment.

## AWS CloudShell

AWS CloudShell is used to:

- Clone this GitHub repository
- Run the EC2 creation script
- Create the EC2 instance
- Create/configure the security group
- Display the EC2 public IP and SSH command

## AWS EC2 Ubuntu Server

After the EC2 instance is created, connect to it using SSH.

The following tasks are performed **inside the EC2 server**:

- Install Apache
- Install Nginx
- Install PHP and PHP-FPM
- Install Composer
- Install MariaDB
- Install Laravel
- Create the Laravel database
- Configure Apache
- Configure Nginx
- Configure Laravel
- Verify the deployment

## Complete Deployment Flow

```text
AWS CloudShell
      |
      | Clone repository
      |
      | Run create-ec2.sh
      |
      v
AWS EC2 Ubuntu
      |
      | SSH
      v
Clone repository
      |
      +--> Install packages
      +--> Install Composer
      +--> Install Laravel
      +--> Create MariaDB database
      +--> Configure Apache
      +--> Configure Nginx
      +--> Configure Laravel
      +--> Verify
      |
      v
Laravel Application
```

---

# 1. AWS CloudShell — Create the EC2 Instance

Open **AWS CloudShell** from the AWS Management Console.

Clone the repository:

```bash
git clone https://github.com/Aditi06-Mishra/Laravel-Setup-apache-nginx.git
cd Laravel-Setup-apache-nginx
```

Make the EC2 creation script executable:

```bash
chmod +x cloud-shell/create-ec2.sh
```

Run the EC2 creation script:

```bash
./cloud-shell/create-ec2.sh
```

The script creates the EC2 infrastructure and displays the instance details, including the public IP address and SSH command.

> **Important:** Do not run the Laravel installation scripts from CloudShell. The Laravel installation scripts are executed after connecting to the EC2 Ubuntu server.

---
# 2. Connect to the EC2 Instance

After `create-ec2.sh` finishes, it will display the EC2 instance ID, public IP address, and an SSH command.

### Step 1 — Find the private key

Run:

```bash
find ~ -name "laravel-apache-nginx-key.pem" 2>/dev/null
```

You should see:

```text
/home/cloudshell-user/Laravel-Setup-apache-nginx/laravel-apache-nginx-key.pem
```

### Step 2 — Set the correct permissions

Run:

```bash
chmod 400 /home/cloudshell-user/Laravel-Setup-apache-nginx/laravel-apache-nginx-key.pem
```

### Step 3 — Connect to the EC2 instance

Use the full path to the private key:

```bash
ssh -i /home/cloudshell-user/Laravel-Setup-apache-nginx/laravel-apache-nginx-key.pem ubuntu@YOUR_PUBLIC_IP
```

For example:

```bash
ssh -i /home/cloudshell-user/Laravel-Setup-apache-nginx/laravel-apache-nginx-key.pem ubuntu@16.179.28.216
```

> **Important:** Do not use `ssh -i laravel-apache-nginx-key.pem ...` unless the `.pem` file is actually located in your current directory.

If SSH asks:

```text
Are you sure you want to continue connecting (yes/no/[fingerprint])?
```

enter:

```text
yes
```

A successful connection will show an Ubuntu prompt similar to:

```text
ubuntu@ip-172-31-26-165:~$
```

This confirms that you are successfully connected to the EC2 instance.
# 3. Clone the Repository on EC2

Run these commands **inside the EC2 terminal**:

```bash
cd /var/www
sudo git clone https://github.com/Aditi06-Mishra/Laravel-Setup-apache-nginx.git
cd Laravel-Setup-apache-nginx
```
# Go to the Laravel project directory
cd ~/Laravel-Setup-apache-nginx


Make the Laravel installation scripts executable:

```bash
sudo chmod +x scripts/*.sh
```

> **Important:** `cloud-shell/create-ec2.sh` does not need to be made executable on EC2. It is only used from AWS CloudShell to create the EC2 instance.

---

# 4. Install Required Packages

Run:

```bash
./scripts/01-install-packages.sh
```

The script installs:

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

# 5. Install Composer

# Ensure the project is owned by the ubuntu user
sudo chown -R ubuntu:ubuntu ~/Laravel-Setup-apache-nginx

# Install Composer

Run:
```bash
./scripts/02-install-composer.sh
```

Verify Composer:

```bash
composer --version
```

---

# 6. Install Laravel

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

# 7. Create the MariaDB Database

Set a secure database password:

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
User:     laravel_user
Host:     127.0.0.1
Port:     3306
```

> **Security:** Never commit the database password to GitHub.

---

# 8. Configure Apache

Run:

```bash
./scripts/05-configure-apache.sh
```

Apache is configured as:

```text
Port:        8081
DocumentRoot: /var/www/laravel/public
ServerName:  laravel-apache.com
```

Laravel's `public` directory is used as the Apache document root.

Test the Apache configuration:

```bash
sudo apache2ctl configtest
```

Expected:

```text
Syntax OK
```

---

# 9. Configure Nginx

Run:

```bash
./scripts/06-configure-nginx.sh
```

Nginx is configured as:

```text
Port:       8082
Root:       /var/www/laravel/public
ServerName: laravel-nginx.com
```

Nginx uses PHP-FPM through:

```text
/run/php/php8.3-fpm.sock
```

Test the Nginx configuration:

```bash
sudo nginx -t
```

Expected:

```text
syntax is ok
test is successful
```

---

# 10. Configure Laravel

Run:

```bash
./scripts/07-configure-laravel.sh
```

The Laravel `.env` file should contain the database configuration:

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

Generate the Laravel application key:

```bash
cd /var/www/laravel
sudo -u www-data php artisan key:generate --force
```

Clear the Laravel configuration cache:

```bash
sudo -u www-data php artisan config:clear
```

Clear the application cache:

```bash
sudo -u www-data php artisan cache:clear
```

---

# 11. Verify the Deployment

Run:

```bash
./scripts/08-verify.sh
```

The verification script checks:

- Laravel
- PHP
- PHP-FPM
- Apache
- Nginx
- MariaDB
- Listening ports
- Apache configuration
- Nginx configuration

A successful verification should show Apache listening on:

```text
*:8081
```

and Nginx listening on:

```text
*:8082
```

---

# 12. Test Apache

Apache runs on port `8081`.

## Local Test

Run inside EC2:

```bash
curl -I http://127.0.0.1:8081
```

Expected:

```text
HTTP/1.1 200 OK
```

## Public IP Test

Replace `YOUR_EC2_PUBLIC_IP` with the EC2 public IPv4 address:

```bash
curl -I http://YOUR_EC2_PUBLIC_IP:8081
```

Expected:

```text
HTTP/1.1 200 OK
```

---

# 13. Test Nginx

Nginx runs on port `8082`.

## Local Test

Run inside EC2:

```bash
curl -I http://127.0.0.1:8082
```

Expected:

```text
HTTP/1.1 200 OK
```

## Public IP Test

Replace `YOUR_EC2_PUBLIC_IP` with the EC2 public IPv4 address:

```bash
curl -I http://YOUR_EC2_PUBLIC_IP:8082
```

Expected:

```text
HTTP/1.1 200 OK
```

---

# 14. Final Application Testing

Open the Laravel application in a web browser.

### Apache

```text
http://YOUR_EC2_PUBLIC_IP:8081
```

### Nginx

```text
http://YOUR_EC2_PUBLIC_IP:8082
```

Both URLs should display the Laravel application.

The same Laravel application is served through:

```text
Apache → :8081
Nginx  → :8082
```

Both web servers use:

```text
/var/www/laravel/public
```

as the application document root.

---

# 15. Database Verification

Test the Laravel database user:

```bash
mysql -u laravel_user -p -h 127.0.0.1 -D laravel
```

You can also run:

```bash
mysql -u laravel_user -p -h 127.0.0.1 -D laravel \
-e "SELECT DATABASE(), USER();"
```

Expected database:

```text
laravel
```

Expected user:

```text
laravel_user@localhost
```

---

# 16. Useful Verification Commands

## Check Apache

```bash
sudo systemctl status apache2
```

## Check Nginx

```bash
sudo systemctl status nginx
```

## Check PHP-FPM

```bash
sudo systemctl status php8.3-fpm
```

## Check MariaDB

```bash
sudo systemctl status mariadb
```

## Check Listening Ports

```bash
sudo ss -lntp
```

Expected application ports:

```text
*:8081
*:8082
```

## Check Apache Configuration

```bash
sudo apache2ctl configtest
```

## Check Nginx Configuration

```bash
sudo nginx -t
```

---

# 17. Laravel Logs

If Laravel returns an HTTP `500` error, check the Laravel log:

```bash
sudo tail -n 50 /var/www/laravel/storage/logs/laravel.log
```

Check the database-related `.env` settings:

```bash
grep -E '^(DB_CONNECTION|DB_HOST|DB_PORT|DB_DATABASE|DB_USERNAME|SESSION_DRIVER|CACHE_STORE)=' \
/var/www/laravel/.env
```

Clear configuration:

```bash
cd /var/www/laravel
sudo -u www-data php artisan config:clear
```

Clear application cache:

```bash
sudo -u www-data php artisan cache:clear
```

---

# 18. Nginx 502 Troubleshooting

If Nginx returns `502 Bad Gateway`, check PHP-FPM:

```bash
sudo systemctl status php8.3-fpm
```

Check the PHP-FPM socket:

```bash
ls -l /run/php/php8.3-fpm.sock
```

Check Nginx configuration:

```bash
sudo nginx -t
```

---

# 19. Apache 500 Troubleshooting

If Apache returns `500 Internal Server Error`, first check the Laravel log:

```bash
sudo tail -n 50 /var/www/laravel/storage/logs/laravel.log
```

Then clear Laravel configuration:

```bash
cd /var/www/laravel
sudo -u www-data php artisan config:clear
```

Clear the Laravel cache:

```bash
sudo -u www-data php artisan cache:clear
```

Verify the database configuration:

```bash
grep -E '^(DB_CONNECTION|DB_HOST|DB_PORT|DB_DATABASE|DB_USERNAME|SESSION_DRIVER|CACHE_STORE)=' \
.env
```

---

# 20. Laravel Permissions

If Laravel reports permission errors, check ownership:

```bash
sudo chown -R www-data:www-data /var/www/laravel
```

Set permissions for Laravel's writable directories:

```bash
sudo chmod -R 775 /var/www/laravel/storage
sudo chmod -R 775 /var/www/laravel/bootstrap/cache
```

---

# 21. Security

Never commit sensitive information to GitHub.

Do not commit:

```text
.env
*.pem
*.key
AWS credentials
database passwords
API keys
```

The project includes a `.gitignore` file:

```gitignore
*.pem
*.key
.env
.env.*
!.env.example
/vendor/
/node_modules/
/storage/*.key
.DS_Store
```

For a production environment, additional security hardening should be implemented, including:

- HTTPS
- Domain configuration
- Restricted SSH access
- Security-group hardening
- Regular OS updates
- Database security
- Secrets management
- Backups
- Monitoring
- Log management

---

# 22. AWS Security Group

The EC2 security group should allow the required application traffic.

Required ports:

| Port | Purpose |
|---:|---|
| 22 | SSH |
| 8081 | Apache |
| 8082 | Nginx |

Port `3306` should not be publicly exposed unless there is a specific requirement.

---

# 23. DNS

DNS configuration is **not included in the completed deployment**.

The application can currently be accessed using the EC2 public IPv4 address:

```text
http://YOUR_EC2_PUBLIC_IP:8081
http://YOUR_EC2_PUBLIC_IP:8082
```

A domain can be configured later by pointing an A record to the EC2 public IP.

> **Important:** DNS maps a domain name to an IP address. It does not directly map a domain to ports `8081` and `8082`.

---

# 24. Deployment Checklist

```text
[x] AWS CloudShell setup
[x] EC2 creation
[x] Ubuntu EC2 setup
[x] Apache installation
[x] Nginx installation
[x] PHP installation
[x] PHP-FPM configuration
[x] Composer installation
[x] Laravel installation
[x] MariaDB installation
[x] Laravel database configuration
[x] Apache configuration
[x] Nginx configuration
[x] Laravel configuration
[x] Apache local HTTP testing
[x] Nginx local HTTP testing
[x] Apache public HTTP testing
[x] Final Laravel application testing
[x] End-to-end Laravel deployment
[ ] DNS configuration
```

---

# 25. Project Objective

The objective of this project is to demonstrate a reproducible Laravel deployment on AWS EC2 using two web servers.

```text
                    Laravel
                       |
                 PHP-FPM 8.3
                  /       \
                 /         \
            Apache        Nginx
             :8081         :8082
```

Both Apache and Nginx serve the same Laravel application.

---


GitHub:

https://github.com/Aditi06-Mishra
