#!/bin/bash

set -Eeuo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
SOURCE_DIR="$SCRIPT_DIR/src"
PUBLIC_DIR="$SCRIPT_DIR/public"

command -v pandoc >/dev/null 2>&1 || {
  echo "error: pandoc is required to build this site" >&2
  exit 1
}

STAGING_DIR=$(mktemp -d "$SCRIPT_DIR/.build.XXXXXX")
OUTPUT_DIR="$STAGING_DIR/public"
trap 'rm -rf "$STAGING_DIR"' EXIT

mkdir -p "$OUTPUT_DIR"

cp "$SOURCE_DIR/index.html" "$OUTPUT_DIR/index.html"
cp "$SOURCE_DIR/style.css" "$OUTPUT_DIR/style.css"

for project in "$SOURCE_DIR"/projects/*; do
  [ -d "$project" ] || continue

  slug=$(basename "$project")
  project_output="$OUTPUT_DIR/projects/$slug"

  mkdir -p "$project_output/posts"

  cp "$project/style.css" "$project_output/style.css"

  if [ -d "$project/images" ]; then
    cp -R "$project/images" "$project_output/images"
  fi

  pandoc "$project/index.md" \
    --standalone \
    --template="$project/template.html" \
    -o "$project_output/index.html"

  for post in "$project"/posts/*.md; do
    [ -f "$post" ] || continue

    name=$(basename "$post" .md)

    pandoc "$post" \
      --standalone \
      --template="$project/template.html" \
      -o "$project_output/posts/$name.html"
  done
done

rm -rf "$PUBLIC_DIR"
mv "$OUTPUT_DIR" "$PUBLIC_DIR"
