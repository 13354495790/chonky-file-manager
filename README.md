# Remote Files

Remote Files is a standalone React frontend and Rust API.

## Features

- Browse folders under a configured root; switch between list and grid layouts, search, sort, and navigate breadcrumbs.
- Create text, Markdown, YAML, JSON, or PNG files from typed or pasted clipboard content.
- Upload one or more files with the picker or by dropping them into the file list.
- Delete individual files and empty folders, copy an item's absolute path, download files, and persist Favorites with custom labels.
- Require a bearer token for all filesystem operations and reject paths outside the configured root.

## Deploy with Docker

Install Docker Engine with the Compose v2 plugin, then run:

```bash
./run.sh
```

The script creates a private `.env` with a random access token, builds both containers, and starts the app at `http://localhost:8080`. The default file root is `./files`; Favorites are stored separately in `.remote-file-manager-data`. Keep the printed token private. Set `FILE_MANAGER_HOST_ROOT` or `FILE_MANAGER_PORT` before running to use a different host folder or local port. Stop the foreground deployment with Ctrl+C; run `docker compose up -d --build` to start it in the background after the initial setup.

Pushing a `v*` tag publishes versioned backend and frontend images to GitHub Container Registry through `.github/workflows/deploy.yml`. For a fork, set `IMAGE_NAMESPACE=ghcr.io/owner/repository` in `.env` to select its published images.

## Run from source

Install Node.js 20+ and Rust (stable), configure the API, then start it:

```bash
cd backend
export FILE_MANAGER_ROOT="$HOME"
export FILE_MANAGER_TOKEN="$(openssl rand -hex 32)"
cargo run --release
```

In another terminal, run `cd frontend && npm install && npm run dev -- --host 127.0.0.1`, open the Vite URL, and enter the token. The API binds to `127.0.0.1:8181` by default; `FILE_MANAGER_DATA_DIR` selects where Favorites are persisted.

The Docker deployment binds the web interface to localhost. For remote access, use an SSH tunnel or VPN, or place it behind a TLS-enabled reverse proxy. Do not expose the API or Vite development server directly to the public internet. The token is an application-level bearer secret, not a substitute for HTTPS. The configured file root is the only area visible to the API; symlinks are omitted from listings and resolved paths are checked against the canonical root. Upload and clipboard-created files are limited to 100 MiB.

> AI生成
