#!/usr/bin/env bash
# Usage: tool/bump_version.sh <major|minor|patch|build> ["changelog note"]
set -euo pipefail
cd "$(dirname "$0")/.."
cur=$(grep -E '^version:' pubspec.yaml | awk '{print $2}')
name=${cur%+*}; build=${cur#*+}
IFS=. read -r ma mi pa <<<"$name"
case "${1:-build}" in
  major) ma=$((ma+1)); mi=0; pa=0;;
  minor) mi=$((mi+1)); pa=0;;
  patch) pa=$((pa+1));;
  build) ;;
  *) echo "usage: $0 major|minor|patch|build [note]"; exit 1;;
esac
build=$((build+1))
new="$ma.$mi.$pa+$build"
sed -i.bak -E "s/^version: .*/version: $new/" pubspec.yaml && rm pubspec.yaml.bak
printf '\n## %s - %s\n- %s\n' "$new" "$(date +%F)" "${2:-Release}" >> CHANGELOG.md
echo "Version: $cur -> $new"
echo "Next: git commit -am 'Release $new' && git tag v${new%+*} && git push --follow-tags"
