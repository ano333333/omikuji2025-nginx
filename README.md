# omikuji2025-nginx

Nginx server setup using Nix flakes for the Omikuji 2025 project.

## Overview

This repository contains a Nix flake configuration to run an nginx server that:
- Listens on port 3000
- Serves static files from the `dist/` directory
- Only allows access to paths under `/dfa542e8-462a-4882-983b-55f93526f9ed/*`
- Returns 404 for all other paths

## Prerequisites

- [Nix](https://nixos.org/download.html) with flakes enabled
- Git

### Enable Nix Flakes

If you haven't enabled flakes yet, add the following to your Nix configuration:

```bash
# ~/.config/nix/nix.conf or /etc/nix/nix.conf
experimental-features = nix-command flakes
```

## Quick Start

### 1. Clone the repository

```bash
git clone <repository-url>
cd omikuji2025-nginx
```

### 2. Start the nginx server

```bash
nix run
```

The server will start in the foreground on port 3000.

### 3. Access the server

Open your browser or use curl:

```bash
# Valid path - serves dist/index.html
curl http://localhost:3000/dfa542e8-462a-4882-983b-55f93526f9ed/index.html

# Invalid path - returns 404
curl http://localhost:3000/
```

## Development

### Enter development shell

```bash
nix develop
```

This provides access to nginx and displays helpful information about the configuration.

### View logs

Logs are written to temporary files:
- Access log: `/tmp/nginx_access.log`
- Error log: `/tmp/nginx_error.log`

```bash
# View access log
tail -f /tmp/nginx_access.log

# View error log
tail -f /tmp/nginx_error.log
```

### Stop the server

Since the server runs in the foreground, press `Ctrl+C` to stop it.

## Project Structure

```
.
├── flake.nix          # Nix flake configuration with nginx setup
├── flake.lock         # Locked dependencies
├── dist/              # Static files directory
│   └── index.html     # Sample HTML file
├── .gitignore         # Git ignore rules
└── README.md          # This file
```

## Configuration

The nginx configuration is defined in `flake.nix`:

- **Port**: 3000
- **Allowed path prefix**: `/dfa542e8-462a-4882-983b-55f93526f9ed/`
- **Static files root**: `dist/` directory
- **Worker processes**: 1
- **Daemon mode**: Off (runs in foreground)

## Adding Static Files

Place your static files in the `dist/` directory. They will be accessible at:

```
http://localhost:3000/dfa542e8-462a-4882-983b-55f93526f9ed/<filename>
```

Example:
- `dist/style.css` → `http://localhost:3000/dfa542e8-462a-4882-983b-55f93526f9ed/style.css`
- `dist/app.js` → `http://localhost:3000/dfa542e8-462a-4882-983b-55f93526f9ed/app.js`

## Troubleshooting

### Port already in use

If port 3000 is already in use, you'll see an error. Either:
1. Stop the process using port 3000
2. Modify the port in `flake.nix` (line 39: `listen 3000;`)

### Permission denied errors

Ensure you have write permissions to `/tmp/` for log files.

## License

This project configuration is provided as-is for the Omikuji 2025 project.
