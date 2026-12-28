#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
command -v xcodebuild >/dev/null || { echo 'Cần macOS với Xcode.' >&2; exit 1; }
command -v xcodegen >/dev/null || { echo 'Cần XcodeGen: brew install xcodegen' >&2; exit 1; }
xcodegen generate
build_dir="${PWD}/build-unsigned"
rm -rf "$build_dir"
mkdir -p "$build_dir/Payload"
xcodebuild -project RonaldoGoat.xcodeproj -scheme RonaldoGoat -configuration Release -sdk iphoneos -derivedDataPath "$build_dir/DerivedData" CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
app="$build_dir/DerivedData/Build/Products/Release-iphoneos/RonaldoGoat.app"
test -d "$app" || { echo 'Không tìm thấy app đã build.' >&2; exit 1; }
cp -R "$app" "$build_dir/Payload/"
(cd "$build_dir" && /usr/bin/zip -qry RonaldoGoat-unsigned.ipa Payload)
echo "IPA chưa ký: $build_dir/RonaldoGoat-unsigned.ipa"
