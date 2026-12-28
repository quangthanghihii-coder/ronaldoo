# Build Ronaldo Goat bằng Theos trên iPhone

Đây là cấu hình thử nghiệm cho iPhone đã jailbreak, dựa trên mẫu SwiftUI của Theos. Mã SwiftUI gốc được dùng chung; dự án Xcode và workflow GitHub Actions vẫn còn. Không cần Apple ID để biên dịch nhưng để cài IPA phải ký lại theo công cụ của bạn.

## Yêu cầu

- Terminal chạy trên iPhone jailbreak và Theos đã cài theo hướng dẫn chính thức: https://theos.dev/docs/installation-ios
- Công cụ make, clang, zip và **Swift compiler chạy trên iOS**. Swift runtime có sẵn trong iOS không đồng nghĩa có compiler. Cần iOS SDK 16 trở lên có module SwiftUI, tương thích compiler và được cấp phép sử dụng. Không tự tải SDK không rõ nguồn gốc.
- Ít nhất iOS 16; máy XS Max dùng kiến trúc arm64. Compiler và SDK tương thích không được cung cấp kèm repo; tài liệu Theos xác nhận Swift trên iOS nhưng không đảm bảo mọi bản Swift/SDK có thể build app này.
- Git (hoặc tải source ZIP từ GitHub và giải nén). Đủ dung lượng lưu trữ.

## Chẩn đoán

Trong terminal thông thường, không chạy mọi lệnh bằng root:

```sh
git clone https://github.com/quangthanghihii-coder/ronaldoo.git
cd ronaldoo
export THEOS="$HOME/theos"
sh theos/check-environment.sh
```

Nếu Theos của bạn nằm ở nơi khác, thay đường dẫn `THEOS` cho đúng. Gửi kết quả kiểm tra và tên jailbreak để xác định có thiếu Swift compiler/SDK hoặc gặp vấn đề rootless không. Kiểm tra chỉ liệt kê công cụ, không chứng minh toolchain tương thích.

## Thử tạo IPA

Sau khi đã có toolchain và SDK tương thích:

```sh
sh theos/build-ipa.sh
```

Kết quả dự kiến: `theos/output/RonaldoGoat-theos.ipa`. Script tạo IPA từ app do `make stage` sinh ra. Theos có thể đã ký ad-hoc: đây không phải đảm bảo IPA hoàn toàn chưa ký. Dùng công cụ phù hợp để ký lại/cài theo chứng chỉ của bạn. Không chia sẻ chứng chỉ hoặc khóa riêng. Script chỉ đóng gói, không tự cài app hay sửa hệ thống.

Nếu muốn gói jailbreak `.deb`, có thể chạy `cd theos && make package`; cách cài, định dạng và vị trí app phụ thuộc jailbreak rootful/rootless. Không tự chạy cài đặt nếu chưa xác định scheme tương thích. Không dùng package `.deb` cho sideload thông thường.

Chưa có iPhone jailbroken hoặc toolchain iOS trong môi trường phát triển để kiểm thử compile, SDK, đóng gói và cài đặt. Nếu build thất bại, gửi dòng lỗi đầu tiên cùng vài dòng trước và sau; không gửi API key. API-Football vẫn cần key riêng.
