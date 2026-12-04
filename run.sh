#!/bin/sh
set -eu

if ! docker compose version >/dev/null 2>&1; then
  echo "Docker Compose v2 is required." >&2
  exit 1
fi

if ! docker info >/dev/null 2>&1; then
  echo "The Docker daemon is not running." >&2
  exit 1
fi

if [ -z "${FILE_MANAGER_HOST_ROOT+x}" ] && [ -f .env ]; then
  FILE_MANAGER_HOST_ROOT=$(sed -n 's/^FILE_MANAGER_HOST_ROOT=//p' .env | head -n 1)
fi
FILE_MANAGER_HOST_ROOT=${FILE_MANAGER_HOST_ROOT:-./files}
if [ -z "${FILE_MANAGER_PORT+x}" ] && [ -f .env ]; then
  FILE_MANAGER_PORT=$(sed -n 's/^FILE_MANAGER_PORT=//p' .env | head -n 1)
fi
FILE_MANAGER_PORT=${FILE_MANAGER_PORT:-8080}
mkdir -p "$FILE_MANAGER_HOST_ROOT" .remote-file-manager-data

if [ ! -f .env ]; then
  token=$(openssl rand -hex 32)
  (umask 077; {
    printf 'FILE_MANAGER_TOKEN=%s\n' "$token"
    printf 'FILE_MANAGER_UID=%s\n' "$(id -u)"
    printf 'FILE_MANAGER_GID=%s\n' "$(id -g)"
    printf 'FILE_MANAGER_HOST_ROOT=%s\n' "$FILE_MANAGER_HOST_ROOT"
    printf 'FILE_MANAGER_PORT=%s\n' "$FILE_MANAGER_PORT"
  } > .env)
fi

if ! grep -q '^FILE_MANAGER_UID=' .env; then
  printf 'FILE_MANAGER_UID=%s\n' "$(id -u)" >> .env
fi
if ! grep -q '^FILE_MANAGER_GID=' .env; then
  printf 'FILE_MANAGER_GID=%s\n' "$(id -g)" >> .env
fi
if ! grep -q '^FILE_MANAGER_HOST_ROOT=' .env; then
  printf 'FILE_MANAGER_HOST_ROOT=%s\n' "$FILE_MANAGER_HOST_ROOT" >> .env
fi
if ! grep -q '^FILE_MANAGER_PORT=' .env; then
  printf 'FILE_MANAGER_PORT=%s\n' "$FILE_MANAGER_PORT" >> .env
fi
chmod 600 .env

token=$(sed -n 's/^FILE_MANAGER_TOKEN=//p' .env | head -n 1)
if [ "${#token}" -lt 24 ]; then
  echo "Set FILE_MANAGER_TOKEN to at least 24 characters in .env." >&2
  exit 1
fi

export FILE_MANAGER_HOST_ROOT
export FILE_MANAGER_UID="$(id -u)"
export FILE_MANAGER_GID="$(id -g)"

printf 'Open http://localhost:%s\nAccess token: %s\n' "$FILE_MANAGER_PORT" "$token"
exec docker compose up --build
