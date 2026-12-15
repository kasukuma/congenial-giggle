#!/bin/sh
set -u

PORT="${PORT:-10000}"

# --- Render のヘルスチェック用に $PORT を開く（IdlePay 自体はポートを開かない） ---
mkdir -p /tmp/www
printf 'ok\n' > /tmp/www/index.html
busybox httpd -p "$PORT" -h /tmp/www

# --- 任意: 以前のサインイン状態を環境変数から復元（エフェメラルディスク対策） ---
if [ -n "${IDLEPAY_STATE:-}" ]; then
  mkdir -p /etc/idlepay
  printf '%s' "$IDLEPAY_STATE" | base64 -d > /etc/idlepay/config.json
fi

# --- 初回リンク（失敗しても落とさずリトライ） ---
if [ -n "${IDLEPAY_KEY:-}" ]; then
  until idlepay login --key "$IDLEPAY_KEY"; do
    echo "[start] login failed; retrying in 60s"
    sleep 60
  done
fi

# --- 共有対象 ---
case "${IDLEPAY_DIRECT:-on}" in
  on|true|1)   idlepay direct on  ;;
  off|false|0) idlepay direct off ;;
esac

# --- 出口 IP をログに残す（rotating IP 判定の監視用） ---
idlepay status --json || true

exec idlepay run
