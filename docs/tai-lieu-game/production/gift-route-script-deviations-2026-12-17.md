# Sai lệch kịch bản route quà siêu thị — 17/12/2026

**Cập nhật 21/12/2026:** Đây là trạng thái trước khi sửa. GIFT-001, 003–007 đã được xử lý theo [nhật ký thực hiện](script-deviation-implementation-2026-12-21.md). GIFT-002 được duyệt giữ nguyên. Một số chỉ số đoạn DOCX trong báo cáo cũ lệch do cách trích xuất; dùng chỉ số đã đối chiếu lại trong nhật ký thực hiện.

## Phạm vi

Đối chiếu bốn món **bộ phá khóa**, **dao và chảo**, **khăn len**, **máy pha cà phê** với các DOCX cùng tên trong `docs/kich ban`. Mỗi món đã chạy bốn người nhận (Leo, Kohi, Shylvie, Hakase) bằng `Game.exe`/RGSS301 trên bản sao QA. Máy pha cà phê chạy cả hai trường hợp cà phê thường và cà phê Atlantis, tổng cộng tám lượt. Bắt đầu từ Test Hub → checkpoint xe bus, đi qua siêu thị, chuẩn bị quà, tiệc, hậu truyện và tới Title. Không kiểm tra lại đoạn từ Silver Wing đến xe bus, minigame hoặc các tương tác tùy chọn khi free roam.

Phần kịch bản gốc trùng nhau giữa các món hoặc người nhận chỉ đối chiếu một lần. Các đoạn riêng như chọn người nhận, chuẩn bị quà, trao quà, quà Hải Quỳ nhận lại và hậu truyện được đối chiếu theo từng nhánh. Bộ QA bật hiện chữ tức thời và rút ngắn thời gian chờ; kết quả không chứng minh nhịp cảnh, âm thanh hay toàn bộ chỉ dẫn sân khấu. Danh sách sai lệch dưới đây đã được kiểm tra lại bằng log thoại/event, không lấy nguyên danh sách gợi ý từ phép so khớp văn bản tự động.

| Món quà | Leo | Kohi | Shylvie | Hakase |
|---|---|---|---|---|
| Bộ phá khóa | Đến đúng ending, Hint 14 | Hint 15 | Hint 16 | Hint 17 |
| Dao và chảo | Hint 6 | Hint 7 | Hint 8 | Hint 9 |
| Khăn len | Hint 10 | Hint 11 | Hint 12 | Hint 13 |
| Máy pha cà phê (thường và Atlantis) | Hint 2 | Hint 3 | Hint 4 | Hint 5 |

Cả 20 lượt (12 lượt cũ và 8 lượt máy pha cà phê) chọn đúng người nhận ở tin nhắn nhóm, giữ đúng biến quà/người nhận và đến đúng ending, không ghi lỗi runtime. Quét các lượt mới: không có khung quá bốn dòng, dòng quá giới hạn 33/40 ký tự, hoặc face trỏ tới file không tồn tại. Quét kỹ thuật không xác định face có đúng nhân vật nói hay không. Các nhánh dao/chảo có đoạn chuẩn bị và hậu truyện đúng người nhận; khăn len có màu/kẹp tương ứng bốn người nhận khi chuẩn bị.

## Sai lệch đã xác nhận

### GIFT-001 — Cảnh quà Hải Quỳ nhận lại dùng cùng máy ép cam ở hầu hết nhánh

**Ưu tiên cao.** Map038 Event 7, từ command 3373; câu đoán “máy ép nước cam MK25 thế hệ R34” ở command 3396. Đoạn này phát trong cả 20 lượt. Theo `Route Khanlen.docx` và `Route Mayphacaphe.docx`, cảnh này **chỉ phù hợp hai nhánh khăn len tặng Kohi và máy pha cà phê tặng Kohi**. Các trường hợp còn lại cần cảnh quà theo người nhận và món quà:

| Món HQ tặng | Leo | Kohi | Shylvie | Hakase |
|---|---|---|---|---|
| Bộ phá khóa | Kohi tặng váy tầng bạc hà | Không có cảnh 11 | Hakase tặng gậy phép | Leo tặng Knuckles |
| Dao và chảo | Kohi tặng bánh phô mai cam | Shylvie tặng Tails | Hakase tặng gậy phép | Leo tặng Knuckles bông tỷ lệ 1:1 |
| Khăn len | Hakase tặng Gundam RG 78-EX | **Máy ép cam — hiện đúng** | Leo tặng Knuckles bông tỷ lệ 1:1 | Kohi tặng váy tầng bạc hà |
| Máy pha cà phê | Hakase tặng Gundam RG 78-EX | **Máy ép cam — hiện đúng** | Leo tặng Knuckles bông tỷ lệ 1:1 | Kohi tặng váy tầng bạc hà |

Vì vậy 14/16 tổ hợp món quà–người nhận vẫn đến ending đúng nhưng xen vào cảnh quà của route khác. Hai biến thể cà phê không tạo thêm loại quà Hải Quỳ nhận lại. Đây là lỗi điều kiện chung, cần sửa theo toàn bộ ma trận thay vì vá từng case riêng.

### GIFT-002 — Cảnh mua quà tại siêu thị thiếu nội dung riêng

**Cần chốt cách thể hiện trước khi sửa.** Map019 Event 34/35/36 trên đường chạy chỉ có lời xem giá, thu ngân và tính tiền. DOCX cảnh 5 còn có Hải Quỳ đi đến kệ, trò chuyện với Bully Quỳ và lấy món; dao/chảo có cảnh chen mua và chọn màu giấy gói cho từng người, khăn len có lời về bộ đan cũ và chọn len, bộ phá khóa có lời riêng khi chọn món. Những câu riêng này không xuất hiện trong 12 đường chạy. Có thể đưa thành tương tác khi free roam, nhưng lượt QA không thấy chúng trên đường mua quà chính; cần đối chiếu thiết kế hiện hành với writer.

### GIFT-003 — Cuộc gọi Alpha dùng face của Hải Quỳ

**Cần sửa diện rộng.** Map038 Event 7 từ command 3319, các câu của Alpha C-61 hiện `HaiQuy_Giangsinh_Emote` trong cửa sổ thoại thường. Ba DOCX đều mô tả hộp thoại/CG điện thoại của Alpha. Ghi nhận ở các nhánh có cuộc gọi; riêng bộ phá khóa → Kohi còn có vấn đề timeline ở GIFT-004. Cần sửa speaker/face và quyết định dùng giao diện tin nhắn cutscene hiện tại.

### GIFT-004 — Bộ phá khóa tặng Kohi có thêm cảnh sai thời điểm

**Ưu tiên cao.** `Route Bophakhoa.docx` ghi Kohi không có cảnh 10 và 12, cảnh 11 cũng ghi “Không có” (đoạn 959, 979, 1034). Runtime vẫn phát cuộc gọi Alpha, cảnh quà máy ép cam và phần chia tay ngay sau tiệc. Hậu truyện Kohi giải thích Silver Wing gọi về sau khi Hải Quỳ đi tìm quà bù, nên cuộc gọi sớm làm sai trình tự. Chi tiết [review bộ phá khóa](lockpick-route-review-2026-12-17.md).

### GIFT-005 — Dao và chảo tặng Shylvie thiếu phần mở quà

**Ưu tiên cao.** `Route DaovaChao.docx` đoạn 859–881: Shylvie mở quà, nhận ra bộ dao/chảo, vui mừng vì đó là thứ định mua và khoe với Leo. Map038 Event 7 nhánh Shylvie (sau command 1492) bỏ các câu này, nhưng vẫn phát “Ố, là gì thế?”, “Hả? Nhìn trước gì cơ?”, “À vậy hả…”, rồi hỏi Kohi về “tương lai”. Người chơi không được nghe món quà là gì hoặc lý do mọi người phản ứng. Cần khôi phục đoạn trao quà và kiểm tra vị trí hiệu ứng trong sequence.

### GIFT-006 — Dao và chảo tặng Leo thiếu câu đáp giải thích “thảm họa”

**Mức vừa.** `Route DaovaChao.docx` đoạn 727 có lời Shylvie “Sự hạnh phúc đó, Kohi à…Họ đã ngăn chặn được thảm họa…tạm thời.” Map038 Event 7 nhánh Leo đi thẳng từ Kohi hỏi “Họ đang nhìn cái gì vậy…” sang Hakase hỏi “Hả, thảm họa nào cơ?” (khoảng command 1101–1103). Cần thêm câu đáp ở đúng vị trí.

### GIFT-007 — Bộ phá khóa tặng Shylvie thiếu hai câu chuẩn bị quà

**Mức vừa.** `Route Bophakhoa.docx` đoạn 564–565 có “Shylvie sẽ nghĩ gì khi nhìn thấy món quà này?” và “Shylvie sẽ thích nó chứ?”. Map037 Event 1 nhảy qua hai câu này. Chi tiết [review bộ phá khóa](lockpick-route-review-2026-12-17.md).

## Chỗ nguồn có lỗi hoặc chưa đủ căn cứ

- `Route Bophakhoa.docx` đoạn 422 gọi món là “Khăn Len”, đoạn 473 trong nhánh Kohi lại nhắc Leo. Không sao chép nguyên văn các chỗ này vào game.
- `Route Khanlen.docx` đoạn 597, trong nhánh Hakase, vẫn ghi khăn đỏ/của Leo; runtime dùng khăn tím xám, kẹp chìa khóa và nhắc Hakase, phù hợp các đoạn còn lại của chính nhánh này. Nên sửa DOCX, không sửa runtime về Leo.
- Một số chỉ dẫn động tác/hiệu ứng trong DOCX không xuất hiện trong log chữ. Cần playtest trực quan trước khi kết luận chúng thiếu. Các khác biệt dấu câu/xuống dòng đơn thuần không được tính là lỗi nội dung.

## Lưu vết

- Bộ phá khóa: `Save/LockQA_20261217/t1`…`t4`; phân tích riêng ở [review bộ phá khóa](lockpick-route-review-2026-12-17.md).
- Dao/chảo và khăn len: `Save/GiftQA_20261217/g2_t1`…`g2_t4`, `g3_t1`…`g3_t4`. `unique-gaps.json` chỉ là danh sách gợi ý để kiểm tra thủ công; nó có thể báo nhầm khi DOCX có chỉ dẫn sân khấu hoặc một câu bị chia thành nhiều cửa sổ thoại.
- Máy pha cà phê: `Save/RemainingScriptQA_20261218/coffee_normal_t1`…`t4` và `coffee_atlantis_t1`…`t4`. Cả tám lượt tới đúng Hint 2–5; không có sai lệch nội dung riêng mới sau khi loại cảnh dùng chung và GIFT-001.
- Hash các file sản xuất trong manifest của cả 8 lượt mới vẫn khớp. Lượt này không sửa event, script, Test Hub, test web app, save thật hoặc bản phát hành.
