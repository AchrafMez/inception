FROM alpine:3.19

RUN apk update && apk add --no-cache nginx

RUN mkdir -p /var/www/html /run/nginx

COPY ./conf/nginx.conf /etc/nginx/nginx.conf
COPY ./tools/index.html /var/www/html/index.html
COPY ./tools/style.css /var/www/html/style.css
COPY ./tools/1337.png /var/www/html/1337.png

EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]
