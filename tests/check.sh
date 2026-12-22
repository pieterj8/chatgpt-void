#!/usr/bin/env bash
# Exercise real signature verification without downloading the app or using sudo.
set -euo pipefail
cd "$(dirname "$0")/.."
bash -n chatgpt-void
./chatgpt-void --help | grep -q -- '--build'
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME=$tmp PATH="$tmp:$PATH"
mkdir "$tmp/fixtures"
base=https://persistent.oaistatic.com/codex-app-prod/linux/deb/dists/stable
curl -q -fsSL "$base/InRelease" -o "$tmp/fixtures/InRelease"
curl -q -fsSL "$base/main/binary-amd64/Packages" -o "$tmp/fixtures/Packages"
cat > "$tmp/curl" <<'STUB'
#!/usr/bin/env bash
set -eu
case "${!#}" in
  */InRelease) cp "$HOME/fixtures/InRelease" InRelease ;;
  */Packages) cp "$HOME/fixtures/Packages" Packages ;;
  *) echo 'Unexpected download' >&2; exit 2 ;;
esac
STUB
printf '%s\n' '#!/bin/sh' 'echo "${TEST_VERSION:-}"' > "$tmp/xbps-query"
chmod +x "$tmp/curl" "$tmp/xbps-query"
output=$(./chatgpt-void --check)
version=${output##*Available: }
[[ $version == chatgpt-void-*_1 ]]
TEST_VERSION="$version" ./chatgpt-void | grep -F 'No newer release'
TEST_VERSION=chatgpt-void-999999.0.0_1 ./chatgpt-void | grep -F 'No newer release'
reject() {
  if ./chatgpt-void --check > "$tmp/log" 2>&1; then
    echo 'Accepted modified metadata' >&2
    exit 1
  fi
  grep -F "$1" "$tmp/log"
}
echo altered >> "$tmp/fixtures/Packages"
reject 'Packages: FAILED'
sed -i 's/^Codename: stable/Codename: altered/' "$tmp/fixtures/InRelease"
reject 'Repository signature verification failed'
echo "All checks passed for $version"
