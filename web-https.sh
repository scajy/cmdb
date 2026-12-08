#!/bin/sh
set -eu

# Keep the image's application routes, including SSH WebSocket and uploads.
config=/etc/nginx/conf.d/default.conf
original=/etc/nginx/cmdb-original.conf
[ -f "$original" ] || cp "$config" "$original"
grep -Eq '^[[:space:]]*listen 80;' "$original" || { echo '无法识别 Web 镜像的 Nginx 监听配置' >&2; exit 1; }
sed 's@^\([[:space:]]*\)listen 80;@\1listen 443 ssl;\n\1include /etc/nginx/cmdb-tls.inc;@' "$original" > "$config"
cat > /etc/nginx/cmdb-tls.inc <<'NGINX'
ssl_certificate /etc/nginx/tls/fullchain.pem;
ssl_certificate_key /etc/nginx/tls/privkey.pem;
ssl_protocols TLSv1.2 TLSv1.3;
location /guacamole/ {
  proxy_pass http://cmdb-win:8080;
  proxy_http_version 1.1;
  proxy_set_header Host $http_host;
  proxy_set_header X-Forwarded-Proto $scheme;
  proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
  proxy_set_header Upgrade $http_upgrade;
  proxy_set_header Connection $connection_upgrade;
  proxy_read_timeout 3600s;
  proxy_buffering off;
}
NGINX
printf '\nserver { listen 80; return 308 %s$request_uri; }\n' "$FRONTEND_ORIGIN" >> "$config"
nginx -t
exec nginx -g 'daemon off;'
