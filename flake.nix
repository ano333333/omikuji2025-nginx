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

        nginxConf = pkgs.substituteAll {
          src = ./nginx.conf.template;
          NGINX_MIME_TYPES = "${pkgs.nginx}/conf/mime.types";
          DIST_PATH = "${toString ./.}/dist/";
        };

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
          program = "${pkgs.writeShellScript "run-nginx-wrapper" ''
            export NGINX_BIN="${pkgs.nginx}/bin/nginx"
            export NGINX_MIME="${pkgs.nginx}/conf/mime.types"
            exec ${./run-nginx.sh}
          ''}";
        };
      }
    );
}
