{
  description = "Nginx server for omikuji2025";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        nginxConf = pkgs.writeText "nginx.conf" ''
          worker_processes 1;
          daemon off;
          error_log logs/error.log;
          pid logs/nginx.pid;

          events {
            worker_connections 1024;
          }

          http {
            include ${pkgs.nginx}/conf/mime.types;
            default_type application/octet-stream;

            access_log logs/access.log;
            sendfile on;
            keepalive_timeout 65;

            client_body_temp_path tmp/nginx_client_body;
            proxy_temp_path tmp/nginx_proxy;
            fastcgi_temp_path tmp/nginx_fastcgi;
            uwsgi_temp_path tmp/nginx_uwsgi;
            scgi_temp_path tmp/nginx_scgi;

            server {
              listen 3000;
              server_name localhost;

              # Ignore all paths except /dfa542e8-462a-4882-983b-55f93526f9ed/*
              location / {
                return 404;
              }

              # Serve static files under the specific path
              location /dfa542e8-462a-4882-983b-55f93526f9ed/ {
                alias ${toString ./.}/dist/;
                try_files $uri $uri/ =404;
              }
            }
          }
        '';

      in
      {
        packages.default = pkgs.nginx;

        devShells.default = pkgs.mkShell {
          buildInputs = [ pkgs.nginx ];

          shellHook = ''
            echo "Nginx development environment"
            echo "To start nginx: nginx -c ${nginxConf}"
            echo "Server will listen on port 3000"
            echo "Access path: http://localhost:3000/dfa542e8-462a-4882-983b-55f93526f9ed/index.html"
          '';
        };

        apps.default = {
          type = "app";
          program = "${pkgs.writeShellScript "run-nginx" ''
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
              include ${pkgs.nginx}/conf/mime.types;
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
                  try_files \$uri \$uri/ =404;
                }
              }
            }
            EOF

            exec ${pkgs.nginx}/bin/nginx -e $PWD/logs/error.log -c $PWD/nginx.conf.runtime
          ''}";
        };
      }
    );
}
