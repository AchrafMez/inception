FROM alpine:3.19

RUN apk update && apk add --no-cache curl

RUN mkdir -p /data && \
    curl -L https://github.com/portainer/portainer/releases/download/2.19.4/portainer-2.19.4-linux-amd64.tar.gz -o /tmp/portainer.tar.gz && \
    tar -xzf /tmp/portainer.tar.gz -C /opt && \
    rm /tmp/portainer.tar.gz

EXPOSE 9443

WORKDIR /opt/portainer

CMD ["./portainer", "--bind", ":9443", "--bind-https", ":9443"]
