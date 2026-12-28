#!/bin/sh
set -eu
cd "$(dirname "$0")"
: "${THEOS:?Hãy đặt THEOS trỏ tới thư mục cài Theos}"
command -v zip >/dev/null 2>&1 || { echo 'Cần cài zip.' >&2; exit 1; }
make clean
make stage
stage="${THEOS_STAGING_DIR:-.theos/_}"
app="$stage/Applications/RonaldoGoat.app"
if [ ! -d "$app" ]; then
  echo "Không tìm thấy $app. Hãy kiểm tra log và THEOS_STAGING_DIR." >&2
  exit 1
fi
output="$PWD/output"
mkdir -p "$output"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/ronaldogoat.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
mkdir -p "$tmp/Payload"
cp -R "$app" "$tmp/Payload/"
rm -f "$output/RonaldoGoat-theos.ipa"
(cd "$tmp" && zip -qr "$output/RonaldoGoat-theos.ipa" Payload)
echo "Đã tạo: $output/RonaldoGoat-theos.ipa"
echo 'Theos có thể đã ký ad-hoc; cần ký lại bằng công cụ cài đặt phù hợp.'
