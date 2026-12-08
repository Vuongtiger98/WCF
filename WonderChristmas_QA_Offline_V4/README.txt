WONDER CHRISTMAS FIESTA — OFFLINE PLAYTEST V4

Mở index.html bằng Chrome hoặc Edge. Trong bản game, file ở
WonderChristmas_QA_Offline_V4/index.html.

PHẠM VI KIỂM THỬ 2026-12-08
- Danh sách chỉ hiện phần chưa được writer xác nhận OK trong result.json ngày
  2026-12-07 và phần cần xem lại sau khi game thay đổi. Thoại được sinh lại từ
  dữ liệu game hiện tại; thoại cũ không còn trong game không hiện trong hàng đợi.
- Các map chuẩn bị quà đã lưu trữ, thư mục ARCHIVED trong RPG Maker và Test Hub
  không nằm trong danh sách thoại cần test.
- Bước kiểm tra chung cho nhiều route chỉ xuất hiện một lần ở Scene hoặc Map.
  Mở ghi chú trên khung để xem các route có cùng cảnh. Những chỗ khác nhau về
  quà, người nhận, lựa chọn hoặc ending vẫn cần test riêng từng nhánh.
- Các event trên cùng map có toàn bộ thoại giống hệt chỉ hiện một bản đại diện;
  ghi chú liệt kê các event còn lại. Map tương tác vẫn có bài test tương tác.
- Cảnh ăn mì mới và hai biến thể Mayu/Bom của minigame câu tôm cần test.

GIỮ NGUYÊN KẾT QUẢ CŨ
- Chép đè toàn bộ thư mục app vào đúng đường dẫn cũ, dùng cùng trình duyệt và
  không xóa dữ liệu trình duyệt. App giữ nguyên mã lưu, các OK, báo lỗi và đề
  xuất trước đây; những khung đã xong chỉ được ẩn khỏi hàng đợi hiện tại.
- App tạo bản sao localStorage trước khi nâng phiên bản nội dung. Nếu chuyển
  app sang đường dẫn khác (ví dụ V3 ngoài game sang V4 trong game), xuất
  result.json ở bản cũ rồi nhập vào bản mới. Trình duyệt có thể coi hai đường
  dẫn file:// là hai nơi lưu riêng; không xóa bản V3 trước khi đã chuyển xong.
- Sau khi lưu báo lỗi/đề xuất và quay lại danh sách, vị trí cuộn cùng bộ lọc
  trong lượt mở app vẫn được giữ. Nút “Về danh sách” không đánh dấu OK; muốn
  xác nhận một khung, bấm “OK”.

KIỂM TRA THOẠI
- Mỗi lần đối chiếu một khung mô tả hoặc thoại. Đề xuất có thể sửa xuống dòng,
  face và cờ pop message. Tối đa 4 dòng; cảnh báo độ rộng chỉ là ước tính theo
  font game, không khóa cứng ở 33 ký tự tiếng Việt.
- Mã nguồn ở mỗi khung ghi Map/Event/Page/Command hoặc file/dòng script để
  sửa trực tiếp. Các đề xuất và lỗi cũ vẫn có trong “Kết quả gửi đi”.
- Sau khi game đổi thoại, sinh lại data/dialogues.js bằng:
  ruby tools/generate_dialogues.rb
  Sau đó cập nhật data/scope.js trước khi phát cho tester.

KHI GỬI KẾT QUẢ
- Xuất report.html và result.json, gửi cả hai file. result.json chứa mã item,
  khung, nguồn và toàn bộ tiến độ để đối chiếu với game.
- Ảnh/video/save minh họa để trong evidence/screenshots, evidence/videos,
  evidence/saves. Face tham chiếu ở faces.
