#!/bin/sh
set -u

PORT="${PORT:-10000}"

# --- Render のポートスキャン/ヘルスチェック用（IdlePay 自体はポートを開かない） ---
mkdir -p /tmp/www
printf 'ok\n' > /tmp/www/index.html
httpd -p "0.0.0.0:${PORT}" -h /tmp/www || echo "[start] httpd failed to bind ${PORT}"

# --- 以前のサインイン状態を復元（エフェメラルディスク対策） ---
if [ -n "${IDLEPAY_STATE:-}" ]; then
  mkdir -p /etc/idlepay
  if printf '%s' "$IDLEPAY_STATE" | base64 -d > /etc/idlepay/config.json 2>/dev/null; then
    echo "[start] state restored"
  else
    echo "[start] state restore failed; will try IDLEPAY_KEY"
    rm -f /etc/idlepay/config.json
  fi
fi

# --- 保存済み設定がないときだけ login（status は未リンクでも成功扱いになる） ---
if [ ! -s /etc/idlepay/config.json ]; then
  if [ -n "${IDLEPAY_KEY:-}" ]; then
    until idlepay login --key "$IDLEPAY_KEY"; do
      echo "[start] login failed; retrying in 60s"
      sleep 60
    done
  else
    echo "[start] not linked and no IDLEPAY_KEY; waiting"
  fi
fi

# --- 共有対象 ---
case "${IDLEPAY_DIRECT:-on}" in
  on|true|1)   idlepay direct on  || true ;;
  off|false|0) idlepay direct off || true ;;
esac

idlepay status --json || true

exec idlepay run
