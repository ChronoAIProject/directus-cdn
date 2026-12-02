#!/bin/sh
set -eu

# The native workflow runs this script before any mise tools are on PATH.
stage=$(mktemp -d "${RUNNER_TEMP:?missing Actions temporary directory}/chrono-mise.XXXXXXXX")
case "$(uname -s)-$(uname -m)" in
    Linux-x86_64) asset=linux-x64; digest=9c12c24f5eac6b6357e5265e2629166cc3005459037f5d747680a99e375ff2ab ;;
    Darwin-arm64) asset=macos-arm64; digest=87b2bd5a1b88a612ee8856df23499404b115870b5a8a8e008763c7cd51c8d412 ;;
    *) echo "Unsupported hosted platform" >&2; exit 1 ;;
esac
curl --fail --silent --show-error --location "https://github.com/jdx/mise/releases/download/v2026.11.12/mise-v2026.11.12-$asset" --output "$stage/mise"
(cd "$stage" && printf '%s  mise\n' "$digest" | shasum -a 256 -c -)
chmod 700 "$stage/mise"
export PATH="$stage:$PATH"
mise trust
sh .chrono-harness/install-tools.sh
printf '%s\n' "$stage" >> "$GITHUB_PATH"
mise bin-paths >> "$GITHUB_PATH"

