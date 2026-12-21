
FROM php:8.3-apache

# Install Laravel-required PHP extensions
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    libzip-dev \
    libcurl4-openssl-dev \
    libonig-dev \
    libxml2-dev \
    unzip \
    && docker-php-ext-install \
    pdo_mysql \
    bcmath \
    zip \
    curl \
    mbstring \
    xml \
    && rm -rf /var/lib/apt/lists/*

# Enable Apache modules
RUN a2enmod rewrite headers

# Serve Laravel from the public directory
RUN sed -ri 's!/var/www/html!/var/www/html/public!g' \
    /etc/apache2/sites-available/000-default.conf

RUN printf '<Directory /var/www/html/public>\n\
    AllowOverride All\n\
    Require all granted\n\
</Directory>\n' > /etc/apache2/conf-available/laravel.conf \
    && a2enconf laravel

WORKDIR /var/www/html

# Copy application files
COPY . .

# Verify required Laravel files exist
RUN test -f vendor/autoload.php \
    && test -f public/index.php

# Prepare writable Laravel directories
# Prepare writable Laravel directories
RUN mkdir -p storage/framework/cache \
    storage/framework/sessions \
    storage/framework/views \
    storage/logs \
    bootstrap/cache \
    && chown www-data:www-data /var/www/html \
    && chown -R www-data:www-data storage bootstrap/cache \
    && chmod -R ug+rwX storage bootstrap/cache

# Render uses port 10000
RUN sed -i 's/Listen 80/Listen 10000/' /etc/apache2/ports.conf \
    && sed -i 's/:80>/:10000>/' /etc/apache2/sites-available/000-default.conf

EXPOSE 10000

CMD ["sh", "-c", "if [ -n \"$APP_KEY\" ] && [ -n \"$DB_HOST\" ]; then touch /var/www/html/.env /var/www/html/storage/installed && chown www-data:www-data /var/www/html/.env /var/www/html/storage/installed && chmod 600 /var/www/html/.env /var/www/html/storage/installed; fi && exec apache2-foreground"]
