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

  server {
    listen 3000;
    server_name localhost;

    # Ignore all paths except /dfa542e8-462a-4882-983b-55f93526f9ed/*
    location / {
      return 404;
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
