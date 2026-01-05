#!/usr/bin/env bash

# Create log and temp directories
mkdir -p logs
mkdir -p tmp/nginx_client_body tmp/nginx_proxy tmp/nginx_fastcgi tmp/nginx_uwsgi tmp/nginx_scgi

# Generate nginx config with absolute paths
cat > nginx.conf.runtime <<EOF
worker_processes 1;
daemon off;
error_log $PWD/logs/error.log;
pid $PWD/logs/nginx.pid;

events {
  worker_connections 1024;
}

http {
  include $NGINX_MIME;
  default_type application/octet-stream;

  access_log $PWD/logs/access.log;
  sendfile on;
  keepalive_timeout 65;

  client_body_temp_path $PWD/tmp/nginx_client_body;
  proxy_temp_path $PWD/tmp/nginx_proxy;
  fastcgi_temp_path $PWD/tmp/nginx_fastcgi;
  uwsgi_temp_path $PWD/tmp/nginx_uwsgi;
  scgi_temp_path $PWD/tmp/nginx_scgi;

  # Cloudflare Tunnel real IP configuration
  set_real_ip_from ::1/64;
  set_real_ip_from 127.0.0.1/32;
  real_ip_header CF-Connecting-IP;

  server {
    listen 3000;
    server_name localhost;

    # Ignore all paths except /dfa542e8-462a-4882-983b-55f93526f9ed/*
    location / {
      return 404;
    }

    # Proxy API requests to localhost:8080
    location /dfa542e8-462a-4882-983b-55f93526f9ed/api/ {
      proxy_pass http://localhost:8080/api/;
      proxy_set_header Host \$host;
      proxy_set_header X-Real-IP \$remote_addr;
      proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
      proxy_set_header X-Forwarded-Proto \$scheme;
      proxy_set_header CF-Connecting-IP \$http_cf_connecting_ip;
    }

    # Serve static files under the specific path
    location /dfa542e8-462a-4882-983b-55f93526f9ed/ {
      alias $PWD/dist/;
      try_files \$uri =404;
    }
  }
}
EOF

exec $NGINX_BIN -e $PWD/logs/error.log -c $PWD/nginx.conf.runtime
