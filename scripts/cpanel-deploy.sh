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

# Install production dependencies without removing cPanel's node_modules symlink
if [ -L "$APP_DIR/node_modules" ]; then
  echo "==> Syncing production dependencies into cPanel nodevenv symlink"
  npm install --omit=dev --no-audit --no-fund
else
  echo "==> Installing production dependencies (npm ci --omit=dev)"
  npm ci --omit=dev --no-audit --no-fund
fi

# Extract the pre-built .next archive uploaded by GitHub Actions
if [ -f "$APP_DIR/next-build.tar.gz" ]; then
  echo "==> Extracting pre-built .next production bundle"
  rm -rf "$APP_DIR/.next"
  tar -xzf "$APP_DIR/next-build.tar.gz" -C "$APP_DIR"
  rm -f "$APP_DIR/next-build.tar.gz"
else
  echo "==> No next-build.tar.gz found; keeping existing .next directory"
fi

# Keep git working tree clean so future cPanel Git deployments aren't blocked
git checkout -- package-lock.json next-env.d.ts 2>/dev/null || true

echo "==> Restarting Node.js application (tmp/restart.txt)"
mkdir -p "$APP_DIR/tmp"
touch "$APP_DIR/tmp/restart.txt"

echo "==> Deployment complete!"
