#!/usr/bin/env bash
set -euo pipefail

: "${CONTENT_REPOSITORY:?Set CONTENT_REPOSITORY, e.g. owner/cte2-fan-wiki-content}"
CONTENT_BRANCH="${CONTENT_BRANCH:-main}"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

CONTENT_URL="https://github.com/${CONTENT_REPOSITORY}.git"
git clone --depth 1 --branch "$CONTENT_BRANCH" "$CONTENT_URL" "$TMP_DIR/content"

if [[ ! -d "$TMP_DIR/content/wiki" ]]; then
  echo "The content repository must contain a wiki/ directory." >&2
  exit 1
fi
if [[ ! -f "$TMP_DIR/content/glossary.md" ]]; then
  echo "The content repository must contain glossary.md." >&2
  exit 1
fi
if [[ ! -f "$TMP_DIR/content/home.md" ]]; then
  echo "The content repository must contain home.md for the editable homepage." >&2
  exit 1
fi

mkdir -p docs includes
# Remove the previous content but preserve docs/admin/, where Sveltia CMS lives,
# and docs/stylesheets/, which holds the site theme.
find docs -mindepth 1 -maxdepth 1 ! -name admin ! -name stylesheets -exec rm -rf -- {} +
cp -a "$TMP_DIR/content/wiki/." docs/
cp "$TMP_DIR/content/glossary.md" includes/glossary.md
# The editable CMS file at the content repository root becomes the site homepage.
cp "$TMP_DIR/content/home.md" docs/index.md

mkdir -p docs/assets/uploads
if [[ -d "$TMP_DIR/content/assets/uploads" ]]; then
  cp -a "$TMP_DIR/content/assets/uploads/." docs/assets/uploads/
fi

echo "Synced ${CONTENT_REPOSITORY}@${CONTENT_BRANCH} into docs/."
