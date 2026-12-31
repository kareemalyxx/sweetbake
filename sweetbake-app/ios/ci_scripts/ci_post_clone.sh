#!/bin/sh
set -e

echo "=== Xcode Cloud: ci_post_clone.sh started ==="

# Ensure UTF-8 locale (required by CocoaPods) and Homebrew paths FIRST
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
export PATH="/opt/homebrew/bin:/opt/homebrew/opt/node/bin:/usr/local/bin:/usr/local/opt/node/bin:$PATH"
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_NO_INSTALL_CLEANUP=1

# $CI_PRIMARY_REPOSITORY_PATH points to the cloned repo root
ROOT_DIR="${CI_PRIMARY_REPOSITORY_PATH:-${CI_WORKSPACE:-$(pwd)}}"
echo "Repository Root: $ROOT_DIR"

# 1. Install Node.js if missing (use current Homebrew node, not deprecated node@20)
if ! command -v node >/dev/null 2>&1; then
    echo "Node not found in PATH — installing node via Homebrew..."
    brew install node
    export PATH="/opt/homebrew/bin:/opt/homebrew/opt/node/bin:/usr/local/bin:$PATH"
fi

echo "Node path: $(which node)"
echo "Node version: $(node -v)"
echo "NPM version: $(npm -v)"

# 2. Install npm dependencies in sweetbake-app
cd "$ROOT_DIR/sweetbake-app"
echo "Installing npm dependencies in $(pwd)..."
if ! npm ci --legacy-peer-deps; then
    echo "npm ci failed — falling back to npm install --legacy-peer-deps..."
    npm install --legacy-peer-deps
fi

# 3. Install CocoaPods if missing
if ! command -v pod >/dev/null 2>&1; then
    echo "CocoaPods not found — installing cocoapods..."
    brew install cocoapods || gem install cocoapods --no-document
fi

echo "Pod path: $(which pod)"
echo "Pod version: $(pod --version)"

# 4. Run pod install in sweetbake-app/ios
cd "$ROOT_DIR/sweetbake-app/ios"
echo "Running pod install in $(pwd)..."
if ! pod install --repo-update; then
    echo "pod install --repo-update failed — retrying pod install..."
    pod install
fi

echo "=== Xcode Cloud: ci_post_clone.sh finished successfully ==="
# Trigger build check
# Trigger build check 2
# Trigger build check 3
# Trigger build check 4
