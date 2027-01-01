#!/usr/bin/env bash
set -euo pipefail

# Usage: ./publish.sh /path/to/obsidian/publish-folder
# Or set OBSIDIAN_BLOG_DIR=/path/to/obsidian/publish-folder

SOURCE_DIR="${1:-${OBSIDIAN_BLOG_DIR:-}}"

if [[ -z "$SOURCE_DIR" ]]; then
  echo "Usage: ./publish.sh /path/to/obsidian/publish-folder"
  exit 1
fi

if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "Error: Directory not found: $SOURCE_DIR"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST_DIR="$SCRIPT_DIR/src/content/blog"

mkdir -p "$DEST_DIR"

# Copy .md and .mdx files from Obsidian folder without deleting existing imported posts
rsync -av --include="*/" --include="*.md" --include="*.mdx" --exclude="*" "$SOURCE_DIR/" "$DEST_DIR/"

cd "$SCRIPT_DIR"

if [[ -z "$(git status --porcelain)" ]]; then
  echo "No changes to publish."
  exit 0
fi

npm run build

git add src/content/blog/
git commit -m "Publish notes from Obsidian ($(date +%Y-%m-%d))"
git push

echo "Published! GitHub Actions will deploy shortly."
