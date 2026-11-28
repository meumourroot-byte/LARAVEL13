FROM php:8.3-fpm-alpine

RUN apk add --no-cache \
    nginx \
    curl \
    zip \
    unzip \
    libpng-dev \
    libjpeg-turbo-dev \
    freetype-dev \
    oniguruma-dev \
    mysql-client \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install pdo pdo_mysql mbstring exif pcntl bcmath gd

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html
COPY . .

RUN composer install --no-dev --optimize-autoloader

RUN mkdir -p storage/framework/{sessions,views,cache} bootstrap/cache /run/nginx \
    && chown -R www-data:www-data storage bootstrap/cache /var/www/html \
    && chmod -R 775 storage bootstrap/cache

# Nginx ក្នុង container ស្ដាប់លើ port 8080 ហើយបញ្ជូនទៅ PHP-FPM (127.0.0.1:9000)
RUN tee /etc/nginx/http.d/default.conf > /dev/null <<'EOF'
server {
    listen 8080;
    server_name _;
    root /var/www/html/public;
    index index.php index.html;

    location / {
        try_files $uri $uri/ /index.php?$query_string;
    }

    location ~ \.php$ {
        include fastcgi_params;
        fastcgi_pass 127.0.0.1:9000;
        fastcgi_index index.php;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
    }
}
EOF

EXPOSE 8080

CMD sh -c "php-fpm -D && nginx -g 'daemon off;'"