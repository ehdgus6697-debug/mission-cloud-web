#!/bin/bash
# Amazon Linux 2023용. SSH로 전달하여 sudo bash로 실행합니다.
set -eu

dnf install -y nginx

cat > /usr/share/nginx/html/index.html <<'HTML'
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Hello Cloud</title>
  <style>
    body { margin: 0; padding: 24px; min-height: 90vh; display: grid; place-items: center; background: #f4f7fb; color: #172033; font-family: sans-serif; }
    main { width: min(100%, 460px); padding: 32px; box-sizing: border-box; border-radius: 16px; background: white; border: 1px solid #dbe3ed; }
    h1 { margin: 12px 0; font-size: 36px; }
    p { line-height: 1.7; }
    small { color: #276749; }
    a { color: #2457c5; }
  </style>
</head>
<body>
  <main>
    <small>NGINX WEB SERVER</small>
    <h1>Hello Cloud</h1>
    <p>간단한 클라우드 웹 서비스입니다.<br>웹 서버가 정상적으로 응답하고 있습니다.</p>
    <a href="/health">서버 상태 확인하기</a>
  </main>
</body>
</html>
HTML

cat > /etc/nginx/nginx.conf <<'NGINX'
user nginx;
worker_processes auto;
error_log /var/log/nginx/error.log;
pid /run/nginx.pid;
events { worker_connections 512; }
http {
    include /etc/nginx/mime.types;
    access_log /var/log/nginx/access.log;
    server {
        listen 80;
        server_name _;
        root /usr/share/nginx/html;
        index index.html;
        charset utf-8;
        location = /health {
            default_type text/plain;
            return 200 "OK\n";
        }
    }
}
NGINX

nginx -t
systemctl enable --now nginx
systemctl reload nginx
