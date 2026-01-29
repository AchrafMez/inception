FROM alpine:3.19

RUN apk update && apk add --no-cache redis

RUN mkdir -p /data

COPY ./conf/redis.conf /etc/redis.conf

EXPOSE 6379

CMD ["redis-server", "/etc/redis.conf"]
