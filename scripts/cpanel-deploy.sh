#!/bin/bash
set -euo pipefail

# Resolve repository / app root directory
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$APP_DIR"

echo "==> Starting cPanel Next.js deployment in $APP_DIR"

# Locate and activate cPanel Node.js Selector virtual environment (nodevenv)
REL_PATH="${APP_DIR#"$HOME/"}"
ACTIVATE_SCRIPT=""

if [ -d "$HOME/nodevenv/$REL_PATH" ]; then
  # Pick the highest available Node version in this app's nodevenv
  ACTIVATE_SCRIPT="$(ls -1d "$HOME/nodevenv/$REL_PATH"/*/bin/activate 2>/dev/null | sort -V | tail -n 1 || true)"
fi

if [ -z "$ACTIVATE_SCRIPT" ]; then
  echo "ERROR: Could not find cPanel nodevenv activate script under $HOME/nodevenv/$REL_PATH"
  echo "Ensure the app is configured in cPanel -> Setup Node.js App."
  exit 1
fi

echo "==> Activating Node.js environment: $ACTIVATE_SCRIPT"
# CloudLinux's activate script references unset variables (e.g. CL_VIRTUAL_ENV)
set +u
# shellcheck disable=SC1090
source "$ACTIVATE_SCRIPT"
set -u

echo "==> Node $(node -v) | npm $(npm -v)"

export NEXT_TELEMETRY_DISABLED=1

# Install dependencies without removing cPanel's node_modules symlink.
# --include=dev ensures TypeScript/Tailwind build tools install even when NODE_ENV=production.
if [ -L "$APP_DIR/node_modules" ]; then
  echo "==> Installing dependencies into cPanel nodevenv symlink (npm install)"
  npm install --include=dev --no-audit --no-fund
else
  echo "==> Installing dependencies (npm ci)"
  npm ci --include=dev --no-audit --no-fund
fi

echo "==> Building Next.js application (webpack bundler for cPanel symlink compatibility)"
npx next build --webpack

# Keep git working tree clean so future cPanel Git deployments aren't blocked
git checkout -- package-lock.json next-env.d.ts 2>/dev/null || true

echo "==> Restarting Passenger application (tmp/restart.txt)"
mkdir -p "$APP_DIR/tmp"
touch "$APP_DIR/tmp/restart.txt"

echo "==> Deployment complete!"

