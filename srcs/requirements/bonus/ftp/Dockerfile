FROM alpine:3.19

RUN apk update && apk add --no-cache vsftpd

RUN mkdir -p /var/ftp

COPY ./tools/start.sh /usr/local/bin/start.sh
RUN chmod +x /usr/local/bin/start.sh

EXPOSE 21 21100-21110

ENTRYPOINT ["/usr/local/bin/start.sh"]
