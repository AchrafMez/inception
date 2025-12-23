FROM alpine:3.19

RUN apk update && apk add --no-cache php81 php81-fpm php81-mysqli php81-json php81-curl php81-dom php81-exif php81-fileinfo php81-mbstring php81-openssl php81-xml php81-zip php81-phar curl tar \wget

RUN addgroup -S www-data 2>/dev/null || true && \
    adduser -D -S -h /var/www -s /sbin/nologin -G www-data www-data 2>/dev/null || true

RUN mkdir -p /var/www/html /run/php

RUN wget https://wordpress.org/latest.tar.gz -O /tmp/wordpress.tar.gz && \
    tar -xzf /tmp/wordpress.tar.gz -C /tmp && \
    mv /tmp/wordpress/* /var/www/html/ && \
    rm -rf /tmp/wordpress.tar.gz /tmp/wordpress

RUN chown -R www-data:www-data /var/www/html /run/php

COPY conf/www.conf /etc/php81/php-fpm.d/www.conf

EXPOSE 9000

CMD ["/usr/sbin/php-fpm81", "-F"]