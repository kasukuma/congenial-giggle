FROM ghcr.io/idlepay/idlepay:latest

# Render のヘルスチェック用に $PORT を開けるための httpd
RUN apk add --no-cache busybox-extras || true

COPY start.sh /start.sh
RUN chmod +x /start.sh

ENTRYPOINT ["/bin/sh", "/start.sh"]
