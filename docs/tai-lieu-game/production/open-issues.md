# Open issues hiện tại

Tài liệu này chỉ giữ các vấn đề còn mở ở runtime hiện tại. Các câu hỏi lịch sử như “Atlantis chưa dựng”, “Map019 đã đủ 16 tổ hợp chưa” hoặc “event hỏi Leo/Shylvie là event nào” đã được giải quyết và không còn là open issue.

Để duyệt các sai lệch kịch bản theo từng mục và mở vị trí bằng chứng, xem [báo cáo HTML tổng hợp](script-deviations-review-2026-12-20.html). Kết quả áp dụng quyết định ở [nhật ký thực hiện 21/12](script-deviation-implementation-2026-12-21.md).

## Lỗi đã tái hiện, chưa sửa

- **GIFT-002 — nội dung mua quà ở siêu thị:** theo quyết định trong `wcf-script-deviation-decisions.json`, giữ nguyên thiết kế hiện hành. Đây không phải mục cần sửa của đợt này.
- **MKT-001 — cửa ra phòng chế tạo Map063:** player không thể bước vào ô E002 `(4,10)` để quay về văn phòng. Cần chốt ô/hitbox có thể đi tới, sửa và chạy lại lượt vào/ra Map038 ↔ Map063. Xem [báo cáo siêu thị](market-route-test-2026-11-17.md#mkt-001--không-thể-ra-khỏi-phòng-chế-tạo-map063).
- **MKT-002 — NPC thu ngân E005 Map019:** không thể nói chuyện từ phía trước quầy do ô ngăn cách không có Counter và các ô cạnh NPC không tiếp cận được. Cần chốt vùng tương tác, sửa và thử cả page đầu lẫn tương tác lặp. Xem [báo cáo siêu thị](market-route-test-2026-11-17.md#mkt-002--không-thể-nói-chuyện-npc-e005-ở-siêu-thị).

Hai lỗi này vẫn chưa được sửa trong `0.1.0-test.10`; review mì cay và [review các route còn lại 07/12](remaining-routes-review-2026-12-07.md) không đụng Map019/063. **NOODLE-001** (thoại lặp ở cảnh tuyết), **LEO-001** (hai choice cửa hàng bị kẹt) và **ATL-001** (vòng vây mở Save) đã sửa, chạy lại và phát hành trong test.10.

## Cần playtest thủ công

- Chạy ít nhất các nhánh quà nhận lại: bộ phá khóa → Kohi (không có cuộc gọi/cảnh nhận quà), dao/chảo → Shylvie, dao/chảo → Leo, khăn len → Kohi và một nhánh nhận Gundam. Kiểm tra CG quà đóng đúng lúc, cuộc gọi Alpha hiện bằng điện thoại, không bị đen khi đóng chat.
- Chọn quà tại tiệm đá và hai nhánh mua sách Atlantis; kiểm tra chat công bố đúng người nhận trước lúc chuyển cảnh, đọc lại trong điện thoại vẫn còn các tin cũ.
- Chạy toàn bộ 33 đường test được định nghĩa trong `tester-web-app-content-spec.md`, ưu tiên bắt đầu từ Map069 để kiểm tra cả state route, sprite, KUL và dữ liệu điện thoại.
- Kiểm tra timing plugin ở các chuyển cảnh KUL: màn hình phải đen trong lúc transfer nhưng luôn được reveal trước khi trả quyền điều khiển.
- Kiểm tra camera, Pop Message và balloon ở các scene có zoom/focus; static audit không chứng minh được bố cục thực tế ở mọi độ phân giải.
- Kiểm tra Map028 từ đầu mê cung tới lối ra: clone chủ động chạm player, gai chỉ an toàn khi hạ hẳn, đá lăn, thùng lửa, cửa/nút và reset sau lần choáng thứ tư.
- Kiểm tra Map038 với mọi nhóm route: vị trí NPC khi free roam, đường vào/ra các phòng, bốn trận ném tuyết, RAM nhặt/farm và cutscene Diana khi đủ 10 Item 18.
- Kiểm tra save cũ có switch/variable từ phiên bản trước; Test Hub chỉ bảo đảm state sạch cho lượt chơi mới từ checkpoint.

## Asset còn thiếu hoặc đang dùng placeholder

- Chưa có CG đúng chỉ dẫn “Hải Quỳ mỉm cười” ở route giải cứu Vực Sâu.
- Chưa có sprite/face Drosalya và một số face NPC cửa hàng; không thay bằng face nhân vật khác.
- Chưa có sprite Hakase sau khi hấp thụ ma lực hoặc ending CG riêng cho nhánh sách Ma Vương Cổ Đại.
- Một số ending Gallery siêu thị vẫn là artwork placeholder; tên và ID runtime đã ổn định nhưng hình cuối cần artist thay.
- Route mì cay vẫn hiện placeholder chữ `[ẢNH BÌNH STING 20 LÍT]` tại Map038 E118 vì chưa có ảnh bình Sting 20 lít.
- Pose né hoàn chỉnh cho Snowball Rhythm vẫn cần spritesheet riêng; runtime hiện dùng offset/scale sprite.

## Nội dung cần người phụ trách duyệt

- Map059 cửa hàng vũ khí hiện là cutscene tự chạy tới Map037, trong khi Map057/058 trả free roam và kế hoạch test trước đây ghi cả ba cửa hàng là free roam. Cần xác nhận Map059 có chủ ý khác hai cửa hàng kia hay cần đổi thành tương tác chọn khiên.
- Hai nguồn siêu thị còn khác nhau ở cách gọi “Wanderer/siêu thị” và đại từ của Kohi; runtime đang dùng ngữ cảnh siêu thị và gọi Kohi là “bà”.
- Quyết định có bổ sung portrait cho quái vật Vực Sâu hay tiếp tục giữ các câu thoại vô diện.
- Các map/scene chưa được gán BGM cố ý fade out về im lặng để dễ phát hiện; bổ sung nhạc theo `systems/audio-map.md`, không tự chọn bài ngoài danh sách đã duyệt.

## Nợ kỹ thuật đã biết

- Switch 3, Variable 4 và Variable 20 có lịch sử dùng chồng ý nghĩa; không cấp thêm chức năng mới vào các ID này.
- Fixed Pictures vẫn dùng Switch 98 cho nhiều mục đích cũ.
- Một số event legacy còn tên `EVxxx`; chỉ đổi tên khi đã xác định chắc chức năng và không dựng lại vị trí event do người dùng chỉnh trong RPG Maker.
- Các file kế hoạch cũ đã được gắn nhãn lịch sử. Không dùng chúng làm runtime spec nếu mâu thuẫn với `routes/README.md`, `maps/README.md` hoặc registry hệ thống.

## Đã xác nhận bằng static audit

- Ma trận siêu thị 4 món × 4 người nhận: đầy đủ preparation, party, epilogue, Test Hub và hint.
- Tất cả cảnh chuẩn bị quà đang hội tụ ở Map037; Map047/049/051/060/065 không còn incoming transfer.
- Map024 dùng parallax `falling_base`, 16 layer, vị trí player `(8,6)` và lối ra `(8,13)`.
- Map028 không dùng trigger hù cũ; cơ chế clone, choáng/reset, gai, đá lăn, cửa/nút và ánh sáng đều có runtime handler.
- Kế hoạch BGM hiện có entry cho 64 map và Title dùng `mainmenu`.

Static audit không thay cho playtest trong VX Ace.
