#!/usr/bin/env bash
# Exercise real signature verification without downloading the app or using sudo.
set -euo pipefail
cd "$(dirname "$0")/.."
bash -n chatgpt-void
help=$(./chatgpt-void --help)
[[ $help == *--build* ]]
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
  *.deb) echo corrupt > app.deb ;;
  *) exit 1 ;;
esac
STUB
cat > "$tmp/xbps-query" <<'STUB'
#!/bin/sh
if [ -n "${TEST_ERROR:-}" ]; then exit "$TEST_ERROR"; fi
[ -n "${TEST_VERSION:-}" ] || exit 2
echo "$TEST_VERSION"
STUB
chmod +x "$tmp/curl" "$tmp/xbps-query"
reject() {
  local expected=$1
  shift
  if ./chatgpt-void "$@" > "$tmp/log" 2>&1; then
    echo "Expected failure containing $expected" >&2
    exit 1
  fi
  grep -F "$expected" "$tmp/log" >/dev/null || { cat "$tmp/log" >&2; exit 1; }
}
unset TEST_VERSION TEST_ERROR
reject 'Usage:' --invalid
reject 'Usage:' ''
reject 'Expected at most one option' --check extra
output=$(./chatgpt-void --check)
version=${output##*Available: }
[[ $version =~ ^chatgpt-void-[0-9.]+_[0-9]+$ ]]
TEST_VERSION="$version" ./chatgpt-void | grep -F 'No newer release'
TEST_VERSION=chatgpt-void-999999.0.0_1 ./chatgpt-void | grep -F 'No newer release'
TEST_ERROR=13 reject 'Cannot query installed package' --check
TEST_VERSION=invalid reject 'Unexpected installed package version' --check
TEST_VERSION=chatgpt-void-1.0.0_1 reject 'app.deb: FAILED' install
TEST_VERSION="${version%_*}_1" reject 'app.deb: FAILED' install
reject 'app.deb: FAILED' --build
echo altered >> "$tmp/fixtures/Packages"
reject 'Packages: FAILED' --check
sed -i 's/^Codename: stable/Codename: altered/' "$tmp/fixtures/InRelease"
reject 'Repository signature verification failed' --check
[[ -z $(find "$tmp/.cache/chatgpt-xbps" -mindepth 1 -print -quit) ]]
echo "All checks passed for $version"
