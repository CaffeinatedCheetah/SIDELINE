#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
if [ -e .env.junebug ]; then
  echo '.env.junebug already exists; keeping existing credentials.'
  exit 0
fi
command -v openssl >/dev/null
umask 077
# Noclobber prevents a second setup process from replacing database credentials.
set -C
{
  printf 'JUNEBUG_DB_PASSWORD=%s\n' "$(openssl rand -hex 24)"
  printf 'JUNEBUG_AUTH_SECRET=%s\n' "$(openssl rand -hex 32)"
} > .env.junebug
echo 'Created private .env.junebug. Do not share or commit it.'
