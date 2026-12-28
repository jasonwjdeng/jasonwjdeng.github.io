#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

REMOTE="$(git remote get-url origin)"
AUTHOR_NAME="$(git config user.name || echo jasonwjdeng)"
AUTHOR_EMAIL="$(git config user.email || echo jasonwjdeng@users.noreply.github.com)"
MKDOCS=".venv/bin/mkdocs"
if [ ! -x "$MKDOCS" ]; then MKDOCS="mkdocs"; fi

BUILD="$(mktemp -d)"
trap 'rm -rf "$BUILD"' EXIT

"$MKDOCS" build --strict -d "$BUILD"
touch "$BUILD/.nojekyll"

git -C "$BUILD" init -b gh-pages -q
git -C "$BUILD" add -A
git -C "$BUILD" -c user.name="$AUTHOR_NAME" -c user.email="$AUTHOR_EMAIL" commit -qm "deploy html"
git -C "$BUILD" push -f "$REMOTE" HEAD:gh-pages

echo "已发布静态 HTML 到 gh-pages 分支"
