# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Nix-based nginx server configuration for the Omikuji 2025 project. The server serves static files from the `dist/` directory but restricts access to a single UUID-based path prefix (`/dfa542e8-462a-4882-983b-55f93526f9ed/*`). All other paths return 404.

## Common Commands

### Running the server
```bash
# Start nginx server (runs in foreground on port 3000)
nix run

# Enter development shell
nix develop
```

### Viewing logs
Logs are written to the `logs/` directory:
```bash
# View access log
tail -f logs/access.log

# View error log
tail -f logs/error.log
```

### Stopping the server
Press `Ctrl+C` to stop the server (it runs in foreground by default).

## Architecture

### Nix Flake Configuration
The project uses Nix flakes for reproducible builds and runtime environment. The `flake.nix` file defines:

1. **Template substitution**: Uses `pkgs.substituteAll` to inject runtime paths into `nginx.conf.template`:
   - `NGINX_MIME_TYPES`: Path to nginx's mime.types file
   - `DIST_PATH`: Path to the dist/ directory

2. **Apps configuration**: The default app wraps `run-nginx.sh` with environment variables (`NGINX_BIN`, `NGINX_MIME`)

### Runtime Configuration Generation
The `run-nginx.sh` script generates `nginx.conf.runtime` at startup with absolute paths:
- Creates necessary directories (`logs/`, `tmp/nginx_*`)
- Substitutes `$PWD` and environment variables into the runtime config
- Uses `alias` directive (not `root`) for the UUID path to strip the location prefix when serving files

### URL Path Structure
The server only responds to URLs matching:
```
http://localhost:3000/dfa542e8-462a-4882-983b-55f93526f9ed/<filename>
```

Files in `dist/` are served directly under this path. The nginx `alias` directive strips the location prefix, so `dist/index.html` is served at the above URL with `/index.html` appended.

### Template vs Runtime Config
- `nginx.conf.template`: Template with Nix substitution placeholders (`@VARIABLE@`)
- `nginx.conf.runtime`: Generated at runtime with absolute paths (created by `run-nginx.sh`)

The runtime config is necessary because nginx requires absolute paths for log files and temp directories, which are determined at runtime based on `$PWD`.

## Important Notes

- The UUID path prefix (`dfa542e8-462a-4882-983b-55f93526f9ed`) is hardcoded in both the template and runtime script
- Port 3000 is hardcoded; changing it requires editing both the template and runtime script
- The `dist/` directory is gitignored but required at runtime
- Daemon mode is disabled (`daemon off;`) so the server runs in the foreground
