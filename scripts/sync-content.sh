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

mkdir -p docs includes
# Remove the previous content but preserve docs/admin/, where Sveltia CMS lives.
find docs -mindepth 1 -maxdepth 1 ! -name admin -exec rm -rf -- {} +
cp -a "$TMP_DIR/content/wiki/." docs/
cp "$TMP_DIR/content/glossary.md" includes/glossary.md

# The content repository contains only the four articles. Generate a separate
# reader-friendly landing page here so the site root always resolves to /.
cat > docs/index.md <<'EOF'
# CTE2 Fan Wiki

Welcome to the CTE2 Fan Wiki — a community reference for guides and useful game information.

## Browse the guides

- [Glossary](glossary.md) — game terms and terminology.
- [Magic and Item Find](magic-and-item-find.md) — magic find and item discovery.
- [Resistances](resistances.md) — resistance sources and ways to improve them.
- [Runewords](runewords.md) — runes, runed items, and runewords.
EOF

mkdir -p docs/assets/uploads
if [[ -d "$TMP_DIR/content/assets/uploads" ]]; then
  cp -a "$TMP_DIR/content/assets/uploads/." docs/assets/uploads/
fi

echo "Synced ${CONTENT_REPOSITORY}@${CONTENT_BRANCH} into docs/."
