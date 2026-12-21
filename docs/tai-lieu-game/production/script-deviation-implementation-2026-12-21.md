# Thực hiện quyết định sai lệch kịch bản — 21/12/2026

Nguồn duyệt: `wcf-script-deviation-decisions.json`. Đối chiếu thoại với DOCX trong `docs/kich ban`, không dùng bản compact/merge làm nguồn. Không thay vị trí event, dữ liệu tile, page condition hay priority trong các map đã sửa. Các file map gốc trước lượt này được lưu trong `tools/recovery/approved_script_deviations_20261220`.

| Mục | Đã sửa trong game | Nguồn đối chiếu |
|---|---|---|
| GIFT-001 | Map038 E007: chọn cảnh Hải Quỳ nhận quà theo món HQ đã tặng và người nhận; dùng đúng CG váy, bánh, Tails, gậy, Knuckles, Gundam, máy ép cam. | `Route Bophakhoa.docx` đoạn 674–725; `Route DaovaChao.docx` 707–796; `Route Khanlen.docx` 657–726; `Route Mayphacaphe.docx` 767–836. |
| GIFT-003 | Map038 E007: tin nhắn khẩn của Alpha C-61 hiển thị bằng giao diện điện thoại và ảnh Alpha. | `Route Bophakhoa.docx` 661–672; `Route DaovaChao.docx` 694–705. |
| GIFT-004 | Map038 E007: bộ phá khóa → Kohi đi thẳng tới trạng thái hậu truyện, không chạy cuộc gọi Alpha, cảnh quà nhận lại và lời tạm biệt sai thời điểm. | `Route Bophakhoa.docx` 660, 674–675, 727. |
| GIFT-005 | Map038 E007: bổ sung Shylvie mở dao/chảo, phản ứng, lời giải thích và CG `Combodaochao`. | `Route DaovaChao.docx` 555–582. |
| GIFT-006 | Map038 E007: thêm câu Shylvie đáp Kohi trước khi Hakase hỏi về “thảm họa”. | `Route DaovaChao.docx`, nhánh Leo trong cảnh trao quà. |
| GIFT-007 | Map037 E001: khôi phục hai câu Hải Quỳ tự hỏi về món quà cho Shylvie. | `Route Bophakhoa.docx` 272–275. |
| ROUTE-001 | Map057 E002, Map058 E002, Map059 E001: thay các cửa sổ thoại mô phỏng chat bằng chat điện thoại thật; nối tiếp lịch sử nhóm đã có. | `NhantinLeo.docx` 326–385. |
| ROUTE-002 | Map064 E002/E003/E004: sau khi chọn đá, phát chat công bố đúng người nhận và lưu vào điện thoại. Chuyển bốn tin của Shylvie bị đặt nhầm ở nhánh kim cương Kohi sang nhánh Congo Tourmaline. | `NhantinShylvie.docx` 244–321. |
| ROUTE-003 | Map023 E003 page 4/5: phát và lưu chat tương ứng trước lời kể “Đọc tin nhắn xong…”. | `Xuống Atlantis Mua Sách Phép.docx` 349–379. |
| ROUTE-004 | Map038 E120: thêm chào tặng quà, lời xin mở, câu trả lời và câu Hakase hỏi cuốn sách trước lời Hải Quỳ giải thích. | `Xuống Atlantis Mua Sách Phép.docx` 510–521. |
| ROUTE-005 | Map066 E001: thêm câu hỏi của Hakase về Rainbow Fluorite. | `NhantinShylvie.docx`, cảnh hậu truyện Rainbow Fluorite. |
| ROUTE-006 | Map036 E001 pages 17/24/25/27: khôi phục các ý thiếu của hint 18, 25, 26, 28 trong pop message của Bully Quỳ. | `AFTER ENDING HINT.docx` 140–168, 203–214. |
| GIFT-002 | Giữ nguyên, theo quyết định `keep`. | Quyết định của người duyệt. |

Script nguồn thay đổi: `Scripts/Cutscene Group Chat.rb` thêm preset cuộc gọi Alpha và chat công bố quà; `Scripts/Custom Menu.rb` cho phép nối transcript sau cutscene mà giữ các tin nhắn trước và trạng thái chưa đọc. Hai script đã đồng bộ vào `Data/Scripts.rvdata2`.

Bốn câu hỏi mua đá trong Map064 được xuống dòng lại theo giới hạn 33 ký tự khi có face; không đổi câu chữ.

Kiểm tra kỹ thuật: cú pháp hai script Ruby hợp lệ; 9 map giữ nguyên tọa độ event, page metadata và tile data so với trước lượt sửa; đủ 16 tổ hợp quà và chỉ một nhánh bộ phá khóa → Kohi bỏ cảnh nhận quà. Thoại ở các event đã chạm không quá bốn dòng hoặc giới hạn 33/40 ký tự. Chat ở tiệm đá mở trước lệnh làm tối/chuyển map. Chưa playtest trực tiếp toàn bộ nhánh trong VX Ace; các trường hợp quan trọng được liệt kê ở `open-issues.md`.

**Vá lỗi 21/12/2026:** Bản test.13 dùng công cụ ghi map thiếu `Table#_dump`, khiến VX Ace báo `dump format error` khi vào map đã sửa. Đã khôi phục chín map từ bản sao trước lượt sửa, bổ sung hàm ghi và áp lại event. Kiểm tra bằng `Game.exe` trong bản thử riêng đã nạp cả chín map; nhánh dao/chảo → Shylvie chạy tới ending. Xem [test.14](releases/0.1.0-test.14.md).
