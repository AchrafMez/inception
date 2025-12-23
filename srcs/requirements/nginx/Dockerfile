FROM alpine:3.19

RUN apk update && apk add nginx openssl 

COPY ./conf/nginx.conf /etc/nginx/nginx.conf
COPY ./tools/generate_ssl.sh /tmp/generate_ssl.sh

RUN chmod +x /tmp/generate_ssl.sh && /tmp/generate_ssl.sh
EXPOSE 443
CMD [ "nginx", "-g", "daemon off;" ]