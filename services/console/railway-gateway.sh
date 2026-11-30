#!/bin/sh
# Gateway start (Railway): validates the sign-in variables, hashes the password
# (Caddy needs bcrypt) and runs Caddy. No deploy-form value stops the deploy:
# a missing or unusable password locks the site instead of opening it.
set -u

log() { echo "[railway-gateway] $*"; }
warn() { echo "[railway-gateway] WARNING: $*" >&2; }

port="${PORT:-8080}"
case "$port" in
'' | *[!0-9]*) warn "PORT='$port' is not a port number; using 8080"; port=8080 ;;
esac
PORT=$port

user=${CONSOLE_USERNAME:-}
case "$user" in
'' | *[!A-Za-z0-9._@-]*)
	warn "CONSOLE_USERNAME='$user' is empty or has characters other than A-Z a-z 0-9 . _ @ -; using 'admin'"
	user=admin
	;;
esac
[ "${#user}" -le 64 ] || { warn "CONSOLE_USERNAME is longer than 64 characters; using 'admin'"; user=admin; }

password=${CONSOLE_PASSWORD:-}
if [ "${#password}" -lt 12 ] || [ "${#password}" -gt 72 ]; then
	# bcrypt uses at most 72 bytes; shorter than 12 is too easy to guess.
	password=$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n')
	warn "CONSOLE_PASSWORD is empty, shorter than 12 or longer than 72 characters."
	warn "The site is LOCKED with a random password nobody knows. Set CONSOLE_PASSWORD"
	warn "(12-72 characters) on the Console service and redeploy it to sign in."
fi

upstream=${CONSOLE_UPSTREAM:-}
if [ -z "$upstream" ]; then
	warn "CONSOLE_UPSTREAM is empty; using logto.railway.internal:3002"
	upstream=logto.railway.internal:3002
fi

BASIC_AUTH_HASH=$(caddy hash-password --plaintext "$password") || {
	warn "caddy hash-password failed; locking the site with a random password"
	BASIC_AUTH_HASH=$(caddy hash-password --plaintext "$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n')")
}
unset CONSOLE_PASSWORD password
BASIC_AUTH_USERNAME=$user
CONSOLE_UPSTREAM=$upstream
export PORT BASIC_AUTH_USERNAME BASIC_AUTH_HASH CONSOLE_UPSTREAM

log "basic auth for user $BASIC_AUTH_USERNAME; console at $CONSOLE_UPSTREAM; port $PORT"
exec caddy run --config /etc/caddy/Caddyfile --adapter caddyfile
