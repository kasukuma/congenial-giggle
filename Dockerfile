FROM ghcr.io/idlepay/idlepay:latest

# httpd は busybox-extras のアプレット。素の busybox では applet not found になる
RUN apk add --no-cache busybox-extras ca-certificates

COPY start.sh /start.sh
RUN chmod +x /start.sh

ENTRYPOINT ["/bin/sh", "/start.sh"]
