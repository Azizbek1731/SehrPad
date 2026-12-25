#!/bin/bash
# Publishes the Windows version from a finished CI run of this repo's main branch. Run on the maintainer's Mac: the signing key never leaves it.
#   windows/publish.sh "what is new"            ordinary update
#   MIN=1.2.0 windows/publish.sh "what is new"  anything older than 1.2.0 must update
#   MIN=1.2.0 LIST_ONLY=1 windows/publish.sh    make the version that is already out required
set -euo pipefail
cd "$(dirname "$0")"
# git GitHub'ga gh hisobi orqali kiradi; umumiy git sozlamalari o'zgarmaydi.
export GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_0=credential.helper GIT_CONFIG_VALUE_0= GIT_CONFIG_KEY_1=credential.https://github.com.helper GIT_CONFIG_VALUE_1='!gh auth git-credential'
REPO=Azizbek1731/SehrPad; TAG=windows; KEY="${SEHRPAD_WINDOWS_KEY:-$HOME/.sehrpad/windows-update.pem}"
V=$(cat VERSION); MIN="${MIN:-}"
[ -f "$KEY" ] || { echo "No signing key: without it no installed copy accepts the update"; exit 1; }
if [ -n "$MIN" ]; then [[ "$MIN" =~ ^[0-9]+(\.[0-9]+)*$ ]] && [ "$(printf '%s\n%s\n' "$MIN" "$V" | sort -V | tail -1)" = "$V" ] || { echo "MIN is wrong or higher than $V"; exit 1; }; fi
PUB=$(openssl ec -in "$KEY" -pubout -outform DER 2>/dev/null | base64 | tr -d '\n')
grep -qF "$PUB" src/PadCore/Release.cs || { echo "This key is not the one built into the app"; exit 1; }
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT

if [ -z "${LIST_ONLY:-}" ]; then
  git fetch -q origin main
  [ -z "$(git status --porcelain .)" ] && [ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || { echo "Commit and push first"; exit 1; }
  # The run that builds and tests exactly this commit.
  SHA=$(git rev-parse HEAD); RUN=
  find_run() { for _ in $(seq 20); do RUN=$(gh run list --repo $REPO --workflow windows.yml --commit "$SHA" --limit 1 --json databaseId -q '.[0].databaseId // empty'); [ -z "$RUN" ] || return 0; sleep 4; done; return 1; }
  find_run || { gh workflow run windows.yml --repo $REPO --ref main >/dev/null; find_run; } || { echo "The Windows build did not start"; exit 1; }
  gh run watch "$RUN" --repo $REPO --interval 20 --exit-status >/dev/null || { echo "The Windows build failed: gh run view $RUN --repo $REPO --log-failed"; exit 1; }
  # GitHub moves the big files into the release itself: they are hundreds of megabytes.
  last() { gh run list --repo $REPO --workflow windows-release.yml --limit 1 --json databaseId -q '.[0].databaseId // 0'; }
  OLD=$(last); gh workflow run windows-release.yml --repo $REPO --ref main -f run="$RUN" >/dev/null; JOB=$OLD
  for _ in $(seq 30); do sleep 3; JOB=$(last || echo "$OLD"); [ "$JOB" = "$OLD" ] || break; done
  [ "$JOB" != "$OLD" ] || { echo "The release job did not start"; exit 1; }
  for _ in $(seq 120); do R=$(gh run view "$JOB" --repo $REPO --json status,conclusion -q '.status+" "+.conclusion' || true); [[ "$R" == completed* ]] && break; sleep 8; done
  [ "$R" = "completed success" ] || { echo "The release job failed: gh run view $JOB --repo $REPO --log-failed"; exit 1; }
fi
# The checksums GitHub keeps for the files that are really in the release.
sha() { gh release view $TAG --repo $REPO --json assets -q ".assets[]|select(.name==\"Sehrpad-$V-$1.exe\").digest" | sed 's/^sha256://'; }
X=$(sha x64); A=$(sha arm64)
[[ "$X" =~ ^[0-9a-f]{64}$ && "$A" =~ ^[0-9a-f]{64}$ ]] || { echo "Sehrpad-$V is not in the release"; exit 1; }
printf '{"version":"%s"%s,"files":{"x64":{"name":"Sehrpad-%s-x64.exe","sha256":"%s"},"arm64":{"name":"Sehrpad-%s-arm64.exe","sha256":"%s"}}}' "$V" "${MIN:+,\"minimum\":\"$MIN\"}" "$V" "$X" "$V" "$A" > "$W/list"
openssl dgst -sha256 -sign "$KEY" -out "$W/sig" "$W/list"
printf '{"data":"%s","sig":"%s"}\n' "$(base64 < "$W/list" | tr -d '\n')" "$(base64 < "$W/sig" | tr -d '\n')" > "$W/update.json"
# The files are already there, so the list never names a missing one. A new release stays a draft until the list is in it.
gh release upload $TAG --repo $REPO --clobber "$W/update.json"
if [ -z "${LIST_ONLY:-}" ]; then gh release edit $TAG --repo $REPO --draft=false --latest=false --title "Sehrpad for Windows $V" --notes "${1:-Sehrpad $V for Windows}"; fi
echo "Published $V${MIN:+, required for anything older than $MIN}"
