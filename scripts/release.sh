#!/bin/bash
# Yangi versiyani hammaga chiqaradi, Mac va Windows birga:
#   ./scripts/release.sh 1.0.1 "Nima yangi"
#   MIN=1.0.1 ./scripts/release.sh 1.0.1 "Nima yangi"    1.0.1 dan eskilar uchun MAJBURIY yangilanish
#   FAQAT_MAC=1 ./scripts/release.sh 1.0.1 "Nima yangi"    Windows'siz
# Kerak: gh dasturi (bir marta `gh auth login`), Keychain'dagi "Sehrpad Signing" sertifikati va ~/.sehrpad/windows-update.pem kaliti.
# Shu ikki kalit yo'qolsa, o'rnatilgan nusxalar yangilanishni qabul qilmay qo'yadi: zaxira nusxasini saqlang, repoga qo'shmang.
set -euo pipefail
cd "$(dirname "$0")/.."
# git GitHub'ga gh hisobi orqali kiradi; umumiy git sozlamalari o'zgarmaydi.
export GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_0=credential.helper GIT_CONFIG_VALUE_0= GIT_CONFIG_KEY_1=credential.https://github.com.helper GIT_CONFIG_VALUE_1='!gh auth git-credential'
REPO=Azizbek1731/SehrPad; V="${1:-}"; NOTE="${2:-Sehrpad $V}"; MIN="${MIN:-}"
xato() { echo "✗ $*" >&2; exit 1; }
eng_katta() { printf '%s\n%s\n' "$1" "$2" | sort -V | tail -1; }

[[ "$V" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || xato 'Versiyani yozing, masalan: ./scripts/release.sh 1.0.1 "Nima yangi"'
command -v gh >/dev/null || xato "gh dasturi yo'q: https://cli.github.com"
gh auth status >/dev/null 2>&1 || xato "Avval GitHub'ga kiring: gh auth login"
security find-identity -p codesigning | grep -q "Sehrpad Signing" || xato "Keychain'da \"Sehrpad Signing\" sertifikati yo'q: boshqa imzo bilan chiqsa, hech kimda yangilanmaydi"
[ -f "${SEHRPAD_WINDOWS_KEY:-$HOME/.sehrpad/windows-update.pem}" ] || xato "Windows yangilanish kaliti yo'q: ~/.sehrpad/windows-update.pem"
[ "$(git branch --show-current)" = main ] || xato "main tarmog'iga o'ting"
git fetch -q origin main && git merge-base --is-ancestor origin/main HEAD || xato "GitHub'da sizda yo'q o'zgarish bor: avval git pull"
if gh release view "v$V" --repo $REPO >/dev/null 2>&1; then xato "v$V allaqachon chiqarilgan"; fi
LAST=$(gh release view --repo $REPO --json tagName -q .tagName 2>/dev/null | sed 's/^v//' || true)
[ -z "$LAST" ] || [ "$(eng_katta "$LAST" "$V")" = "$V" ] || xato "$V oxirgi versiyadan ($LAST) katta bo'lishi kerak"
if [ -n "$MIN" ]; then [[ "$MIN" =~ ^[0-9]+(\.[0-9]+)*$ ]] && [ "$(eng_katta "$MIN" "$V")" = "$V" ] || xato "MIN noto'g'ri yoki $V dan katta"; fi

echo "$V" > VERSION; echo "$V" > windows/VERSION
echo "Hammaga ochiq repoga chiqadigan o'zgarishlar:"; git status --short
read -r -p "Sehrpad $V ni hammaga chiqaraymi? (ha/yo'q) " J; [ "$J" = ha ] || xato "To'xtatildi, hech narsa yuborilmadi"

W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
./scripts/test.sh
OUT="$W" ./scripts/build.sh
LEAF=$(codesign -d -r- "$W/Sehrpad.app" 2>&1 | sed -n 's/.*certificate leaf = H"\([0-9a-f]*\)".*/\1/p')
[ -n "$LEAF" ] && grep -q "$LEAF" Sources/Sehrpad/Updater.swift || xato "Ilova o'zi kutadigan sertifikat bilan imzolanmadi"
ditto -c -k --keepParent "$W/Sehrpad.app" "$W/Sehrpad.zip"
echo "{\"version\":\"$V\"${MIN:+,\"minimum\":\"$MIN\"}}" > "$W/update.json"; plutil -convert json -o /dev/null "$W/update.json"

git add -A; git diff --cached --quiet || git commit -q -m "Sehrpad $V"
git push -q origin main
gh release create "v$V" "$W/Sehrpad.zip" "$W/update.json" --repo $REPO --target "$(git rev-parse HEAD)" --latest --title "Sehrpad $V" --notes "$NOTE"
[ -z "${FAQAT_MAC:-}" ] || { echo "✓ Mac uchun chiqdi. Windows keyinroq: ./windows/publish.sh \"$NOTE\""; exit 0; }
echo "✓ Mac uchun chiqdi. Windows nusxasi GitHub'da yig'ilyapti (taxminan 10–15 daqiqa), oynani yopmang."
MIN="$MIN" ./windows/publish.sh "$NOTE"
