#!/bin/sh
set -u
printf '%s\n' '=== Ronaldo Goat: kiểm tra môi trường ==='
if [ -z "${THEOS:-}" ]; then
  echo 'CHƯA SẴN SÀNG: biến THEOS chưa được đặt. Xem hướng dẫn cài đặt Theos.'
  exit 1
fi
printf 'THEOS=%s\n' "$THEOS"
if [ ! -f "$THEOS/makefiles/common.mk" ]; then echo 'CHƯA SẴN SÀNG: không tìm thấy Theos trong THEOS.'; exit 1; fi
for cmd in make clang zip; do
  if command -v "$cmd" >/dev/null 2>&1; then printf '%s: %s\n' "$cmd" "$(command -v "$cmd")"; else printf 'THIẾU: %s\n' "$cmd"; fi
done
if command -v swiftc >/dev/null 2>&1; then swiftc --version
elif [ -x "$THEOS/toolchain/swift/bin/swiftc" ]; then "$THEOS/toolchain/swift/bin/swiftc" --version
else echo 'THIẾU: swiftc chạy được trên iPhone (Swift runtime không phải compiler).'; fi
printf '%s\n' 'SDK trong thư mục Theos (cần iOS SDK 16+ có SwiftUI):'
if [ -d "$THEOS/sdks" ]; then ls "$THEOS/sdks"; else echo 'Chưa có thư mục SDK.'; fi
printf '%s\n' 'Hãy gửi toàn bộ kết quả này và tên jailbreak nếu cần hỗ trợ cài toolchain.'
