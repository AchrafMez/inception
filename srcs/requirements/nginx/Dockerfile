FROM alpine:3.19

RUN apk update && apk add nginx openssl 

RUN addgroup -g 82 -S www-data 2>/dev/null || true
RUN adduser -u 82 -D -S -G www-data www-data 2>/dev/null || true

COPY ./conf/nginx.conf /etc/nginx/nginx.conf
COPY ./conf/fastcgi_params /etc/nginx/fastcgi_params
COPY ./tools/generate_ssl.sh /tmp/generate_ssl.sh

RUN chmod +x /tmp/generate_ssl.sh && /tmp/generate_ssl.sh

EXPOSE 443

CMD [ "nginx", "-g", "daemon off;" ]