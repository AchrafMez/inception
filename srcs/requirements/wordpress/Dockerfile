FROM alpine:3.19

RUN apk update && apk add --no-cache php81 php81-fpm php81-mysqli php81-json php81-curl php81-dom php81-exif php81-fileinfo php81-mbstring php81-openssl php81-xml php81-zip php81-phar curl tar wget bash netcat-openbsd

RUN ln -s /usr/bin/php81 /usr/bin/php

RUN echo "memory_limit = 256M" > /etc/php81/conf.d/memory.ini

RUN addgroup -S www-data 2>/dev/null || true && \
    adduser -D -S -h /var/www -s /sbin/nologin -G www-data www-data 2>/dev/null || true

RUN mkdir -p /var/www/html /run/php

RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && \
    chmod +x wp-cli.phar && \
    mv wp-cli.phar /usr/local/bin/wp

COPY conf/www.conf /etc/php81/php-fpm.d/www.conf

COPY ./tools/setup.sh /usr/local/bin/setup.sh
RUN chmod +x /usr/local/bin/setup.sh

RUN chown -R www-data:www-data /var/www/html /run/php

WORKDIR /var/www/html

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/setup.sh"]