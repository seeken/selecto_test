#!/bin/sh
# Copy the private selecto_api and selecto_views repos into vendor/ at the
# commits pinned in mix.lock, so `fly deploy` can build without GitHub
# credentials. See vendor/README.md.
set -eu
cd "$(dirname "$0")/.."

: > vendor/COMMITS.tmp
for dep in selecto_api selecto_views; do
  rev=$(sed -n "s/^  \"$dep\": {:git, \"[^\"]*\", \"\([0-9a-f]\{40\}\)\".*/\1/p" mix.lock)
  if [ -z "$rev" ]; then
    echo "vendor: no git pin for $dep in mix.lock" >&2
    exit 1
  fi

  live_var="SELECTO_LIVE_$(echo "$dep" | tr '[:lower:]' '[:upper:]')"
  src=$(printenv "$live_var" || true)
  src=${src:-../$dep}

  if ! git -C "$src" cat-file -e "$rev^{commit}" 2>/dev/null; then
    git -C "$src" fetch --quiet origin
  fi
  if ! git -C "$src" cat-file -e "$rev^{commit}" 2>/dev/null; then
    echo "vendor: commit $rev of $dep is not in $src" >&2
    exit 1
  fi

  rm -rf "vendor/$dep"
  mkdir -p "vendor/$dep"
  git -C "$src" archive "$rev" | tar -x -C "vendor/$dep"
  echo "$dep $rev" >> vendor/COMMITS.tmp
  echo "vendor: $dep at $rev"
done
mv vendor/COMMITS.tmp vendor/COMMITS
