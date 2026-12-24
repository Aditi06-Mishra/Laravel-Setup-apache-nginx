# Laravel Setup with Apache and Nginx on AWS EC2

A Bash-based project for setting up a Laravel application on an Ubuntu AWS EC2 instance using Apache, Nginx, PHP-FPM, MariaDB, and Composer.

The project configures Apache and Nginx to run simultaneously on different ports and serve the same Laravel application.

## Architecture

```text
                         Internet
                            |
                +-----------+-----------+
                |                       |
                |                       |
       laravel-apache.com      laravel-nginx.com
                |                       |
              :8081                   :8082
                |                       |
             Apache                  Nginx
                |                       |
                +-----------+-----------+
                            |
                  /var/www/laravel/public
                            |
                         PHP-FPM
                            |
                         Laravel
                            |
                         MariaDB
```

## Ports

| Service | Port | Purpose |
|---|---:|---|
| SSH | 22 | EC2 administration |
| Apache | 8081 | Laravel through Apache |
| Nginx | 8082 | Laravel through Nginx |
| MariaDB | 3306 | Laravel database |

---

## Project Structure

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

# AWS EC2 Creation

The following script is used to create the EC2 instance:

```text
cloud-shell/create-ec2.sh
```

The script is designed to:

1. Check AWS authentication.
2. Find the default VPC.
3. Find an available subnet.
4. Find an Ubuntu 24.04 LTS AMI.
5. Create or reuse an EC2 key pair.
6. Create or reuse a security group.
7. Configure the required security group ports.
8. Launch a `t3.small` EC2 instance.
9. Wait for the instance to become available.
10. Display the public IP address.
11. Display the SSH command.

### Security Group Ports

```text
22    SSH
80    HTTP
8080  HTTP
8081  Laravel Apache
8082  Laravel Nginx
```

SSH access is restricted to the detected public IP address.

---

# Installation Scripts

## 01 — Install Required Packages

Script:

```text
scripts/01-install-packages.sh
```

Installs:

- Apache
- Nginx
- MariaDB
- PHP 8.3
- PHP CLI
- PHP-FPM
- PHP MySQL
- PHP cURL
- PHP mbstring
- PHP XML
- PHP ZIP
- PHP BCMath
- PHP Intl
- Git
- Curl
- Unzip

---

## 02 — Install Composer

Script:

```text
scripts/02-install-composer.sh
```

Installs Composer globally.

The Composer installer checksum is verified before installation.

Composer is installed at:

```text
/usr/local/bin/composer
```

---

## 03 — Install Laravel

Script:

```text
scripts/03-install-laravel.sh
```

Laravel is installed under:

```text
/var/www/laravel
```

The web server document root is:

```text
/var/www/laravel/public
```

The script also configures Laravel ownership and permissions.

---

## 04 — Create MariaDB Database

Script:

```text
scripts/04-create-database.sh
```

Creates:

```text
Database: laravel
User:     laravel_user
```

The database password is provided through an environment variable.

Example:

```bash
export DB_PASSWORD="your-secure-password"
```

The database password is not stored in Git.

---

# Apache Configuration

## 05 — Configure Apache

Script:

```text
scripts/05-configure-apache.sh
```

Apache is configured to listen on:

```text
8081
```

Laravel document root:

```text
/var/www/laravel/public
```

Server name:

```text
laravel-apache.com
```

The script enables:

```text
rewrite
proxy_fcgi
setenvif
php8.3-fpm
```

Apache configuration is validated using:

```bash
sudo apache2ctl configtest
```

---

## Apache VirtualHost

Configuration file:

```text
apache/laravel.conf
```

The VirtualHost listens on:

```apache
<VirtualHost *:8081>
```

and serves:

```text
/var/www/laravel/public
```

Laravel `.htaccess` support is enabled with:

```apache
AllowOverride All
```

---

# Nginx Configuration

## 06 — Configure Nginx

Script:

```text
scripts/06-configure-nginx.sh
```

Nginx is configured to listen on:

```text
8082
```

Server name:

```text
laravel-nginx.com
```

Laravel document root:

```text
/var/www/laravel/public
```

PHP requests are passed to PHP-FPM through:

```text
/run/php/php8.3-fpm.sock
```

Nginx configuration is validated using:

```bash
sudo nginx -t
```

---

## Nginx Server Block

Configuration file:

```text
nginx/laravel.conf
```

Laravel routing uses:

```nginx
try_files $uri $uri/ /index.php?$query_string;
```

PHP requests are forwarded to PHP-FPM.

---

# Laravel Configuration

## 07 — Configure Laravel

Script:

```text
scripts/07-configure-laravel.sh
```

The script:

1. Creates the Laravel `.env` file.
2. Generates the Laravel application key.
3. Configures the database connection.
4. Clears the Laravel configuration cache.
5. Clears the Laravel application cache.
6. Configures ownership.
7. Configures writable Laravel directories.

Database configuration:

```text
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=laravel
DB_USERNAME=laravel_user
```

The database password is supplied through:

```bash
DB_PASSWORD
```

---

# Verification

## 08 — Verify Deployment

Script:

```text
scripts/08-verify.sh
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

Listening ports can also be checked manually:

```bash
sudo ss -lntp | grep -E ':8081|:8082'
```

---

# Deployment

After the EC2 instance has been created, connect to it using SSH.

Clone the repository:

```bash
git clone https://github.com/Aditi06-Mishra/Laravel-Setup-apache-nginx.git
```

Enter the project:

```bash
cd Laravel-Setup-apache-nginx
```

Make the scripts executable:

```bash
chmod +x scripts/*.sh
```

Set the database password:

```bash
export DB_PASSWORD="your-secure-password"
```

Run the scripts in order:

```bash
./scripts/01-install-packages.sh
./scripts/02-install-composer.sh
./scripts/03-install-laravel.sh
./scripts/04-create-database.sh
./scripts/05-configure-apache.sh
./scripts/06-configure-nginx.sh
./scripts/07-configure-laravel.sh
./scripts/08-verify.sh
```

---

# Expected URLs

After DNS configuration, the intended application URLs are:

```text
http://laravel-apache.com:8081
```

```text
http://laravel-nginx.com:8082
```

For testing before DNS configuration, the domain names can be mapped to the EC2 public IP using the local hosts file.

---

# Validation Performed

All shell scripts were syntax checked using:

```bash
for file in scripts/*.sh; do
    echo "Checking $file"
    bash -n "$file"
done
```

The EC2 creation script was also checked:

```bash
bash -n cloud-shell/create-ec2.sh
```

No shell syntax errors were found during the validation performed.

---

# AWS SCP Limitation

The EC2 creation process could not be completed in the current AWS account because an **AWS Organizations Service Control Policy (SCP)** explicitly denies required EC2 API operations.

The blocked operations include:

```text
ec2:DescribeAvailabilityZones
ec2:DescribeVpcs
ec2:DescribeSubnets
ec2:DescribeImages
```

This is an AWS Organizations permission restriction and is not a shell-script syntax problem.

An authorized AWS Organization administrator must allow the required EC2 actions before the EC2 creation script can complete successfully.

---

# Current Project Status

## Completed

- [x] GitHub repository created
- [x] Project structure created
- [x] AWS EC2 creation script
- [x] Security Group configuration
- [x] Apache configuration
- [x] Apache VirtualHost
- [x] Nginx configuration
- [x] Nginx server block
- [x] PHP-FPM configuration
- [x] Composer installation script
- [x] Laravel installation script
- [x] MariaDB database configuration
- [x] Laravel environment configuration
- [x] Deployment verification script
- [x] Shell syntax validation
- [x] GitHub publication

## Pending

- [ ] EC2 creation after AWS SCP restriction is resolved
- [ ] End-to-end Laravel deployment
- [ ] Laravel database migration testing
- [ ] Apache HTTP testing
- [ ] Nginx HTTP testing
- [ ] DNS configuration
- [ ] Final application testing

> **Note:** The repository contains the deployment scripts and configuration, but the complete end-to-end deployment has not been claimed as successfully tested because EC2 creation is currently blocked by the AWS Organizations SCP.

---

# Technologies Used

```text
AWS EC2
AWS VPC
AWS Security Groups
Ubuntu 24.04 LTS
Apache HTTP Server
Nginx
PHP 8.3
PHP-FPM
MariaDB
Composer
Laravel
Bash
Git
GitHub
```

---

## Repository

GitHub:

https://github.com/Aditi06-Mishra/Laravel-Setup-apache-nginx
