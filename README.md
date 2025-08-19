# Ansible VPS Deployment

This repository contains Ansible playbooks and roles for deploying and managing a VPS server with multiple web applications, databases, and related services.

## Project Overview

This Ansible project automates the deployment and configuration of a complete web server environment, including:

- Web server (Nginx)
- Database server (MariaDB)
- PHP-FPM with multiple PHP versions
- Redis for caching
- Automated SSL certificate management
- Backup and restore functionality
- Deployment tools for web applications (with special support for Laravel)
- Monitoring and maintenance tools

The playbook is designed to support multiple websites and applications on a single VPS, with proper isolation and configuration for each site. It has first-class support for Laravel applications with specialized configuration and deployment features.

## Prerequisites

Before using this Ansible playbook, you need:

- Ansible 2.9 or higher installed on your local machine
- SSH access to the target server
- SSH key for authentication
- Domain names configured to point to your server
- (Optional) Cloudflare DNS for automated SSL certificate management

## Installation

1. Clone this repository:
   ```bash
   git clone <repository-url>
   ```

2. Configure your inventory:
   - Update the `inventory/manual.yaml` file with your server details
   - Create or update host variables in `host_vars/<your-hostname>.yaml`

3. Configure vault for sensitive information:
   - Create a vault file based on the structure in `group_vars/sample-vault.yaml`
   - Encrypt your vault file:
     ```bash
     ansible-vault encrypt group_vars/your-vault.yaml
     ```
   - Decrypt your vault file when needed:
     ```bash
     ansible-vault decrypt group_vars/your-vault.yaml
     ```

## Configuration

### Host Variables

Create host variables file in `host_vars/<your-hostname>.yaml` with the following structure:

```yaml
---
ansible_user: root
ansible_ssh_private_key_file: ~/.ssh/your_private_key

# Server configuration
swap_file_state: present
smart_install_php_versions: [ '8.3' ]
smart_php_version: 8.3
smart_project_root: /var/www
smart_project_type: laravel
smart_subdomain: www
smart_document_root: public
smart_ssl_auth: web  # or dns-cloudflare-*
smart_canonical_prefix: ''  # '' or 'www'

# Tools configuration
smart_webhook_domain: webhook.yourdomain.com
smart_webhook_ssl_auth: dns-cloudflare-yourconfig
smart_tools_domain: phpmyadmin.yourdomain.com
smart_tools_ssl_auth: dns-cloudflare-yourconfig
smart_tools: ['adminer','phpmyadmin']

# Database configuration
smart_mysql_user: your_admin_user
smart_mysql_pass: "{{ vault.mysql.superuser }}"

# Backup configuration
smart_backup:
  files:
    path: b2:your-bucket:/files
    key_id: "{{ vault.backblaze.key_id }}"
    key: "{{ vault.backblaze.key }}"
    encrypt: "{{ vault.backblaze.encrypt_files }}"
    exclude:
      - '*.log'
      - '.git'
    cron:
      hour: '*/4'
      minute: '0'
    keep:
      hourly: 6
      daily: 7
      weekly: 4
      monthly: 12
      yearly: 1

  database:
    directory: /root/db_backup
    path: b2:your-bucket:/database
    key_id: "{{ vault.backblaze.key_id }}"
    key: "{{ vault.backblaze.key }}"
    encrypt: "{{ vault.backblaze.encrypt_database }}"
    cron:
      hour: '0'
      minute: '5'
    keep:
      daily: 7
      weekly: 4
      monthly: 12
      yearly: 1

# Project configuration
smart_project:
  - domain: yourdomain.com
    canonical_prefix: 'www'
    mysql:
      user: your_db_user
      password: "{{ vault.mysql.your_db_password }}"
      database:
        - your_database_name
    git:
      repo: git@github.com:username/repository.git
      ssh_key: deploy_key_name
      branch: master
      secret: "{{ vault.webhook_secret }}"
    features:
      cron: yes
      horizon: yes
      npm: yes
    env:
      APP_NAME: "Your App Name"
      APP_ENV: "production"
      APP_KEY: "{{ vault.app_key.your_app }}"
      APP_URL: "https://www.yourdomain.com"
    project_type: laravel
    ssl_auth: dns-cloudflare-yourconfig
    smtp:
      user: smtp_user
      password: "{{ vault.smtp.password }}"
```

### Vault Configuration

Create an encrypted vault file with sensitive information:

```yaml
vault:
  mysql:
    superuser: "your-secure-password"
    your_db_password: "your-secure-password"

  backblaze:
    key_id: "your-backblaze-key-id"
    key: "your-backblaze-key"
    encrypt_files: "your-encryption-password"
    encrypt_database: "your-encryption-password"

  app_key:
    your_app: "your-laravel-app-key"

  smtp:
    password: "your-smtp-password"

  webhook_secret: "your-webhook-secret"
```

## Usage

### Basic Server Setup

To set up the basic server configuration:

```bash
ansible-playbook -i inventory smart.yaml --limit your-server-hostname
```

### Running Specific Tasks

You can use tags to run specific parts of the playbook:

```bash
# Set up only the database server
ansible-playbook -i inventory smart.yaml --tags database --limit your-server-hostname

# Set up only the web server
ansible-playbook -i inventory smart.yaml --tags web --limit your-server-hostname

# Set up only the backup system
ansible-playbook -i inventory smart.yaml --tags restic --limit your-server-hostname
```

### Running with Vault

If you're using an encrypted vault file, you'll need to provide the vault password:

```bash
ansible-playbook -i inventory smart.yaml --ask-vault-pass
```

Or use a vault password file:

```bash
ansible-playbook -i inventory smart.yaml --vault-password-file ~/.vault_pass.txt
```

## Deployment

Once the server is set up, you can deploy your applications using the built-in deployment tools:

```bash
# On the server
deploy-yourdomain.com
```

Or trigger a deployment via the webhook URL:

```bash
curl -X POST https://webhook.yourdomain.com/deploy/yourdomain.com -H "X-Gitlab-Token: your-webhook-secret"
```

## Backup and Restore

### Backup

Backups are automatically scheduled according to the configuration in your host variables file.

### Restore

To restore from a backup:

1. SSH into your server
2. Run the restore script:
   ```bash
   /root/restore_latest.sh files
   # or
   /root/restore_latest.sh database
   ```

## Monitoring

To check the status of your services:

```bash
# Check supervisor status
sudo supervisorctl status

# Restart supervisor services
sudo supervisorctl restart all

# Check webhook logs
cat /var/log/webhook.log
```

## Laravel Support

This Ansible setup provides specialized support for Laravel applications with features designed to make Laravel deployment and management easier. All Laravel-specific features are optional and can be enabled or disabled based on your project's needs.

### Laravel-specific Configuration

When configuring a Laravel project in your host variables file, you can use the following settings:

```yaml
smart_project:
  - domain: yourdomain.com
    # Set project type to Laravel
    project_type: laravel
    # Laravel-specific features (all are optional)
    features:
      # Enable Laravel scheduler (optional)
      cron: yes
      # Enable Laravel Horizon (optional)
      horizon: yes
      # Enable NPM for frontend assets (optional)
      npm: yes
      # Enable Laravel Telescope (optional)
      telescope: yes
    # Laravel environment variables
    env:
      APP_NAME: "Your App Name"
      APP_ENV: "production"
      APP_KEY: "{{ vault.app_key.your_app }}"
      APP_URL: "https://www.yourdomain.com"
      # Other Laravel-specific environment variables
      QUEUE_CONNECTION: "redis"
      CACHE_DRIVER: "redis"
      SESSION_DRIVER: "redis"
    # Optional: Configure shared directories for Laravel
    deployer:
      shared_dirs:
        - "storage"
        - "bootstrap/cache"
      shared_files:
        - ".env"
      writable_dirs:
        - "bootstrap/cache"
        - "storage"
```

### Laravel Deployment Process

The deployment process for Laravel applications includes:

1. **Code Deployment**: Clones your Laravel repository and sets up the directory structure following the Deployer zero-downtime deployment strategy
2. **Environment Setup**: Generates `.env` file from `.env.example` and your configured variables, preserving existing values when appropriate
3. **Dependency Installation**: Runs `composer install` to install PHP dependencies with optimized autoloader settings
4. **Asset Compilation**: Runs `npm install` and `npm run production` if the NPM feature is enabled
5. **Database Migration**: Runs `php artisan migrate` to update the database schema safely with no downtime
6. **Cache Configuration**: Clears and rebuilds Laravel caches (config, route, view) for optimal performance
7. **Scheduler Setup**: Configures a cron job for Laravel's scheduler if the cron feature is enabled
8. **Horizon Setup**: Configures and manages Supervisor for Laravel Horizon if the horizon feature is enabled
9. **Telescope Setup**: Publishes Laravel Telescope assets if the telescope feature is enabled
10. **Sentry Integration**: Automatically configures Sentry error tracking if Sentry environment variables are provided

All these steps are handled automatically by the deployment process, which uses Deployer under the hood to ensure zero-downtime deployments with automatic rollback on failure.

### Laravel-specific Commands

After deployment, you can use the following commands on the server. The deployment process creates convenient aliases for each project, so you can simply use `cd-yourdomain.com` to navigate to the current release directory:

```bash
# Navigate to the current release directory
cd-yourdomain.com

# Run Laravel scheduler manually
cd-yourdomain.com && php artisan schedule:run

# Restart Horizon (if enabled)
cd-yourdomain.com && php artisan horizon:terminate

# Clear various Laravel caches
cd-yourdomain.com && php artisan cache:clear
cd-yourdomain.com && php artisan config:clear
cd-yourdomain.com && php artisan route:clear
cd-yourdomain.com && php artisan view:clear

# Rebuild optimized caches
cd-yourdomain.com && php artisan config:cache
cd-yourdomain.com && php artisan route:cache

# Run database migrations manually
cd-yourdomain.com && php artisan migrate --force

# View Laravel logs
tail -f /var/www/yourdomain.com/shared/storage/logs/laravel.log

# Check queue status (if using queues)
cd-yourdomain.com && php artisan queue:status

# Run a specific queue worker manually (if needed)
cd-yourdomain.com && php artisan queue:work redis --queue=default --tries=3

# Manually trigger a deployment
deploy-yourdomain.com
```

These commands make it easy to perform common Laravel maintenance tasks directly on the server.

### Nginx Configuration for Laravel

The Ansible setup includes an optimized Nginx configuration for Laravel applications that:

- Properly handles Laravel's front controller pattern with `try_files` directives
- Sets up proper URL routing for Laravel applications using the `$query_string` parameter
- Includes security headers recommended for Laravel:
  - `X-Frame-Options: SAMEORIGIN` to prevent clickjacking
  - `X-XSS-Protection: 1; mode=block` to enable browser XSS protection
  - `X-Content-Type-Options: nosniff` to prevent MIME type sniffing
- Configures PHP-FPM with appropriate settings for Laravel
- Sets up proper handling for static assets with optimized caching
- Protects sensitive Laravel files and directories (like `.env` and `.git`)
- Configures proper error handling with Laravel's error page
- Automatically sets up HTTPS with SSL certificates when available
- Handles canonical domain redirects to ensure consistent URLs

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.
