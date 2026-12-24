#!/bin/sh
set -e
PORT="${PORT:-3000}"
UUID="${RELAY_UUID:-d8a7db56-3f28-441c-b725-0e9098f2d1cf}"
WS_PATH="${WS_PATH:-/live}"

mkdir -p /etc/xray /tmp/body /tmp/proxy /tmp/fastcgi /tmp/uwsgi /tmp/scgi

cat > /etc/xray/config.json <<EOF
{
  "log": {"loglevel": "warning"},
  "inbounds": [
    {
      "listen": "127.0.0.1",
      "port": 10000,
      "protocol": "vless",
      "settings": {
        "clients": [{"id": "${UUID}", "flow": ""}],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": {"path": "${WS_PATH}"}
      }
    }
  ],
  "outbounds": [{"protocol": "freedom"}]
}
EOF

sed -e "s/__PORT__/${PORT}/g" -e "s#__WS_PATH__#${WS_PATH}#g" /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

xray run -c /etc/xray/config.json &
exec nginx -g 'daemon off;'