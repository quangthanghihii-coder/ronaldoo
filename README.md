# Ronaldo Goat 2.0

Ứng dụng SwiftUI iOS 16+ dành cho người hâm mộ: giao diện mới, hồ sơ cá nhân, dòng thời gian câu lạc bộ và đội tuyển có tìm kiếm, danh hiệu tiêu biểu, và thống kê theo mùa/giải đấu qua API-Football.

## Build IPA chưa ký trên Grok Build

1. Đưa mã nguồn vào repository và mở bằng Grok Build. Chọn Cloud Agent chạy macOS với Xcode.
2. Cài XcodeGen nếu chưa có (`brew install xcodegen`).
3. Từ thư mục dự án chạy `./scripts/build-unsigned-ipa.sh`.
4. Thu thập file `build-unsigned/RonaldoGoat-unsigned.ipa` làm artifact và tải về. Đây là gói chưa ký, không cài trực tiếp được: tự ký bằng công cụ và chứng chỉ phù hợp với thiết bị.
5. Nếu phát sinh lỗi, yêu cầu agent sửa, chạy lại build và kiểm tra rằng `Payload/RonaldoGoat.app` nằm trong IPA. Không gửi chứng chỉ hoặc khóa riêng nếu bạn tự ký trên iPhone.

Script sử dụng `-sdk iphoneos` và `CODE_SIGNING_ALLOWED=NO`, tạo ứng dụng cho thiết bị thực thay vì simulator. Script chưa chạy được trong môi trường tạo dự án vì thiếu macOS/Xcode; việc build, tải artifact và ký phải được xác minh trên môi trường thực tế. Đối với TestFlight hoặc App Store, cần archive, export và ký theo quy định của Apple thay vì quy trình IPA chưa ký này.

## Kết nối dữ liệu

Nhập khóa API-Football trong tab Cài đặt. Tab Thống kê cho phép chọn mùa, tải lại và xem dữ liệu theo đội/giải. Endpoint: `GET https://v3.football.api-sports.io/players?id=874&season=YYYY` với header `x-apisports-key`. Xác nhận ID và phạm vi quyền của gói API với nhà cung cấp. Mùa theo năm bắt đầu, không nhất thiết trùng năm lịch hiện tại; nếu không có dữ liệu, hãy thử năm trước.

Dữ liệu tự tải khi mở app và mỗi 5 phút khi ứng dụng hoạt động; cũng có thể làm mới thủ công. Dữ liệu không phải tức thời: phụ thuộc thời gian cập nhật của nguồn, giải đấu, gói và hạn mức. Khoảng làm mới 5 phút có thể vượt hạn mức của một số gói nếu dùng lâu; đổi trong `ContentView.swift` nếu cần. Không chạy nền và không có thông báo bàn thắng. Số liệu được giữ trong phiên đang mở; nếu tải lỗi, app vẫn cho biết thời gian và mùa của lần thành công trước. Dấu gạch ngang nghĩa là nguồn không cung cấp. Không cộng các giải thành tổng sự nghiệp vì dữ liệu có thể thiếu, trùng hoặc không bao phủ đầy đủ. Muốn tổng bàn sự nghiệp đáng tin cậy và sự kiện live cần nguồn được cấp phép có lịch sử và phạm vi đầy đủ, tích hợp backend và đối soát.

Khóa API được lưu bằng AppStorage trong thiết bị để thử nghiệm, không phải Keychain; không thích hợp chia sẻ tài khoản hoặc phân phối công khai. Bản phát hành cần backend an toàn, giới hạn truy cập, bảo vệ khóa, bộ nhớ đệm và quản lý hạn mức. Không đưa khóa thực vào repository hay chat.

Nội dung sự nghiệp và danh hiệu là nội dung tĩnh chọn lọc, không tự cập nhật; đây chưa phải cơ sở dữ liệu đầy đủ về cuộc đời hay sự nghiệp. Không có hình ảnh Ronaldo để tránh sử dụng ảnh chưa rõ giấy phép. Ứng dụng người hâm mộ không chính thức.

## Hiệu ứng giao diện

Trang chủ có ánh đèn sân vận động, hạt sáng và vệt sáng chuyển động; thẻ nội dung xuất hiện dần với viền chuyển sắc và đổ bóng. Tắt trong Cài đặt → Hiệu ứng hoặc bật Giảm chuyển động trong Trợ năng iOS. Animation nền dừng khi app không ở trạng thái hoạt động. Chưa kiểm thử hiệu năng trên thiết bị thực.

## Build tự động bằng GitHub Actions

Vào tab **Actions**, chọn **Build unsigned iOS IPA**, rồi chọn **Run workflow**. Khi chạy thành công, mở lần chạy và tải artifact **RonaldoGoat-unsigned**; giải nén artifact để lấy IPA. Workflow cũng tự chạy sau khi có thay đổi trên nhánh `main`. GitHub có thể áp dụng giới hạn hoặc phí sử dụng macOS runner, tùy tài khoản và repository.
