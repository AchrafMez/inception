FROM alpine:3.19

RUN apk update && apk add --no-cache php81 php81-session php81-mysqli php81-pdo php81-pdo_mysql curl

RUN ln -s /usr/bin/php81 /usr/bin/php

RUN mkdir -p /var/www/html

RUN curl -L https://github.com/vrana/adminer/releases/download/v4.8.1/adminer-4.8.1.php -o /var/www/html/adminer.php

WORKDIR /var/www/html

EXPOSE 8081

CMD ["php", "-S", "0.0.0.0:8081", "-t", "/var/www/html"]
