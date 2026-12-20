# Đối chiếu kịch bản các route còn lại — 18/12/2026

**Cập nhật 21/12/2026:** ROUTE-001–006 đã được sửa theo [nhật ký thực hiện](script-deviation-implementation-2026-12-21.md). Các mô tả bên dưới giữ nguyên làm bằng chứng của trạng thái trước khi sửa.

## Phạm vi và cách đọc kết quả

Chạy 22 đường bằng `Game.exe`/RGSS301 trong bản sao QA, bắt đầu từ checkpoint Test Hub. Đối chiếu log thoại, lệnh event và trạng thái điện thoại với DOCX trong `docs/kich ban`; các cảnh dùng chung chỉ xét một lần. 21 đường tới đúng ending/Title, một đường phòng kho tới điểm bàn giao cho chase Map029. Không có lỗi runtime được harness ghi nhận. Quét thoại của 22 đường không thấy khung quá bốn dòng, dòng vượt giới hạn 33/40 ký tự hoặc face trỏ tới file địa phương không tồn tại. Kết quả này không chứng minh bố cục thoại khi camera đang chuyển động hoặc face có đúng người nói.

| Nhóm | Đường đã chạy | Kết quả nhánh |
|---|---:|---|
| Máy pha cà phê thường và cà phê Atlantis × bốn người nhận | 8 | Hint 2–5 đúng; sai lệch quà nhận lại ghi ở [GIFT-001](gift-route-script-deviations-2026-12-17.md) |
| Leo giới thiệu quán cà phê, cửa hàng ma pháp, cửa hàng vũ khí | 3 | Hint 22–24 đúng |
| Shylvie giới thiệu bốn viên đá | 4 | Hint 25–28 đúng |
| Sách dịch chuyển, sách Ma Vương, nói chuyện chủ tiệm | 3 | Hint 19–21 đúng |
| Mì cay: tin và không tin Aira | 2 | Cả hai tới Hint 18 |
| Phòng kho → ký ức → mê cung; sau chase | 2 | Đường đầu tới Map029; đường sau tới Hint 1 |

Ba món quà bộ phá khóa, dao/chảo, khăn len đã được kiểm tra trong [báo cáo quà siêu thị](gift-route-script-deviations-2026-12-17.md). Như vậy các ID Hint 1–28 đều có đường đối chiếu, nhưng không đồng nghĩa mọi tương tác tùy chọn đã được chơi.

## Xưng hô Hải Quỳ – Shylvie trước khi sửa thoại

Ưu tiên bản xuất web app `D:\Downloads\result.json` ngày 07/12/2026 cho cách xưng hô đã được writer chấp nhận. Cả năm trang Map013 E098 (event Shylvie) đều có trạng thái `pass`. Các đề xuất SUG-085/086/088/091 chỉ dàn lại dòng, giữ nguyên đại từ. Các trang cảnh tiệc Map038 E001 liên quan cũng `pass`.

- **Shylvie → Hải Quỳ:** xưng **“tôi”**, gọi **“bà”** hoặc **“Quỳ”**. Ví dụ Map013 E098 “Tôi tưởng bà đang đi mua đồ?”, “Mà bà trông rảnh ghê. Phụ tôi một tay cái coi”; Map038 E001 “Quỳ à! Bà đến sớm thế?”, “Không phải do tôi!!”.
- **Hải Quỳ → Shylvie:** trong hội thoại riêng Map013 E098 xưng **“tôi”** khi cần đại từ (“Ê mà sao nhận ra tôi nhanh thế?”, “Đang nhắc khéo tôi mua cho Shylvie phải hông?”), thường gọi **“Shylvie”** bằng tên; “bạn” trong “Thì tự lết về đi bạn” là lối trêu đùa của câu đó. Các câu tiệc được duyệt cũng gọi “Shylvie” bằng tên. Không có bằng chứng trong bản xuất này để đặt quy tắc Hải Quỳ luôn gọi Shylvie là “bà”.

Đây là quy tắc cho các cảnh trực tiếp được writer đánh dấu đạt. Bản xuất mới kiểm tra 420/737 khung thoại, nên chưa xác lập đại từ cho mọi cuộc chat hoặc mọi route quà. Không thay hàng loạt “tui”/“tôi” theo một mẫu duy nhất và không lấy đại từ khác trong DOCX cũ để ghi đè những câu đã duyệt.

**Quy tắc đã chốt ngày 20/12/2026:** Khi sửa các sai lệch, giữ nguyên cách gọi Shylvie bằng “bạn”, tên riêng hoặc từ khác không thể hiện giới tính. Nếu xác định một câu đang gọi **Shylvie** là **“ông”**, đổi cách gọi đó thành **“bà”**. Chỉ áp dụng sau khi xác định đúng người được nhắc tới; không thay mọi chữ “ông” trong đoạn thoại vì có thể đang nói về nhân vật khác.

## Sai lệch cần xử lý hoặc duyệt

### ROUTE-001 — Chat nhóm lúc Leo công bố người nhận chưa nằm trong điện thoại

**Mức vừa.** `NhantinLeo.docx`, đoạn thông báo sau khi mua quà (khoảng đoạn 326–385), mô tả cuộc chat nhóm trên điện thoại. Map057 E002, Map058 E002 và Map059 E001 phát nội dung đó bằng các cửa sổ `Show Text` thường, có tiền tố tên người nói. Trạng thái `phone_group_chats` cuối ba đường chỉ có sáu tin mời/chọn cửa hàng ban đầu; cuộc chat công bố quà không được lưu để đọc lại. Nội dung cốt lõi vẫn có, nên đây là sai lệch cách trình bày và lưu lịch sử chat, không phải thiếu toàn bộ thoại. Nên đưa qua preset điện thoại hiện hành và lưu vào chat sau cutscene.

### ROUTE-002 — Chat công bố quà của bốn nhánh đá không chạy

**Ưu tiên cao.** `NhantinShylvie.docx`, khoảng đoạn 244–321, có cuộc chat nhóm tương ứng từng người nhận sau khi Hải Quỳ chọn đá. Bốn đường Map064 chọn đúng Purple Garnet, kim cương hình hạt cà phê, Congo Tourmaline và Rainbow Fluorite, rồi chuyển thẳng Map037. Không thấy cuộc chat công bố quà trong lệnh mua, log thoại hoặc `phone_group_chats` cuối đường; điện thoại chỉ giữ bốn tin mời ban đầu của Shylvie. Cần đặt cuộc chat ở thời điểm sau mua, chọn đúng người nhận, rồi lưu vào điện thoại.

### ROUTE-003 — Chat công bố quà sau khi mua sách Atlantis không chạy

**Ưu tiên cao.** `Xuống Atlantis Mua Sách Phép.docx`, khoảng đoạn 349–379, có chat nhóm báo người nhận sau lúc chọn sách. Map023 E003 đi tiếp vào route sách dịch chuyển hoặc sách Ma Vương mà không thêm cuộc chat này. Map023 còn có câu kể “Đọc tin nhắn xong mắt tôi nổ đom đóm”, nhưng trạng thái `phone_group_chats` của hai route mua sách chỉ giữ các tin trước khi tới tiệm. Câu kể vì vậy đang tham chiếu một cuộc chat người chơi chưa thấy. Cần phát và lưu đúng nhánh chat trước câu kể.

### ROUTE-004 — Cảnh Hakase mở sách Ma Vương bắt đầu giữa cuộc thoại

**Mức vừa.** `Xuống Atlantis Mua Sách Phép.docx`, khoảng đoạn 512–521, có lời chào tặng quà, Hakase xin mở, Hải Quỳ đồng ý, Hakase xem rồi hỏi “Cái này là gì vậy Hải Quỳ?”. Map038 E120 cho Hakase mở gói ngay, sau đó Hải Quỳ đáp “Đây là…sách Ma Vương Cổ Đại...”. Câu hỏi và lời dẫn trước đó không xuất hiện trong đường chạy. Cần khôi phục nhịp hỏi–đáp trước lời giải thích.

### ROUTE-005 — Hậu truyện Rainbow Fluorite thiếu câu hỏi của Hakase

**Mức vừa.** `NhantinShylvie.docx`, khoảng đoạn 529–551, để Hakase hỏi “Cái này là gì vậy Hải Quỳ?” trước khi Hải Quỳ giải thích viên đá. Map066 E001 bắt đầu đoạn này bằng “Đá phong thủy đó Hakase! Đây là Rainbow Fluorite...”. Câu trả lời vẫn đúng nhánh nhưng thiếu câu hỏi gợi mở. Cần bổ sung trước lời đáp.

### ROUTE-006 — Một số ending hint khác lời nguồn

**Cần writer duyệt câu chữ.** Đối chiếu `AFTER ENDING HINT.docx` với Map036 cho thấy:

| Hint | Khác biệt nội dung |
|---|---|
| 25, Purple Garnet | Nguồn có thêm câu “Nếu mà ngươi muốn tặng thì cứ tặng đi, ta không cản đâu”; runtime rút ngắn và không có câu này. |
| 26, kim cương Kohi | Nguồn giải thích vì sao đá phong thủy không hợp Kohi và có câu “chứ tặng cái này tổn thọ”; runtime nén đoạn này. |
| 28, Rainbow Fluorite | Nguồn nhắc ý định tặng Hakase một cuốn sách phép khác trước câu khuyên về áo choàng; runtime bỏ ý dẫn đó. |
| 18, mì cay | Nguồn có đoạn dài về Bad Ending, Best Ending và chơi lại; runtime dùng lời chúc mừng/ngăn hỏi Best Ending ngắn hơn. |

Các hint vẫn chọn đúng ID. Đây là khác biệt nội dung có thể đã biên tập có chủ ý; không tự khôi phục DOCX cũ khi writer chưa chốt bản cuối.

## Chỗ chưa được tính là lỗi game

- `Mua Mi Cay Cho Leo.docx` là bản flow cũ ở nhiều chỗ. Hai đường runtime hiện đúng chỉ dẫn mới hơn của người dùng: tin Aira → mua nguyên liệu ở siêu thị → về nhà ngủ → tới office nấu; không tin Aira → xem TV/ăn mì tại nhà → tới office. Vì vậy không lấy số lượng câu khác giữa DOCX và game làm số bug. Cần writer cập nhật DOCX có thẩm quyền trước khi đối chiếu từng câu của hai nhánh này. [Review mì cay cũ](noodle-route-review-2026-12-07.md) đã ghi các câu được diễn đạt lại.
- Map064 hiện là cửa hàng tương tác tự do theo yêu cầu mới, trong khi `NhantinShylvie.docx` còn tả Hải Quỳ đi qua các kệ như cutscene. Khác biệt hình thức này có chủ ý. Các đoạn hậu truyện đá cũng đã được rút gọn/diễn đạt lại nhưng các mốc chính vẫn có; writer cần duyệt độ trung thành câu chữ nếu muốn sửa thêm.
- `Xuống Atlantis Mua Sách Phép.docx` kể nhánh chủ tiệm và nhánh rượt đuổi gần nhau. Không lấy đoạn rượt đuổi ở phần sau làm nội dung thiếu của ending chủ tiệm. Chat hậu rượt đuổi được phát qua `GroupChatPreset.atlantis_chase_ending` và lưu bằng `PhoneGroupChatSave.save_current_cutscene`; log cửa sổ thoại không ghi nó nhưng script có.
- Bộ QA tiệm đá ban đầu dùng ID/hướng tương tác cũ nên hai lần không tiến được. Đã sửa **chỉ** `tools/qa_shy_native.rb` theo Map064 hiện tại và chạy lại bốn lựa chọn hợp lệ (`rock_*_v2`); không tính hai lần cũ thành bug game. Vị trí event của map và của Test Hub không bị sửa trong lượt này.

## Thứ tự xử lý đề xuất

1. Sửa điều kiện cảnh quà nhận lại GIFT-001 trên cả 16 tổ hợp; đây là sai lệch chung ảnh hưởng nhiều route nhất.
2. Bổ sung và lưu các chat công bố quà ROUTE-001–003 bằng hệ thống điện thoại hiện hành; kiểm tra riêng người nhận trong từng tin.
3. Bổ sung câu dẫn ROUTE-004–005, rồi writer duyệt câu chữ ending hint ROUTE-006.
4. Đồng bộ DOCX mì cay và các đoạn cửa hàng đá với flow đã được duyệt, sau đó mới đối chiếu từng câu lần cuối. Các phần cảnh/timing nêu ở mục giới hạn cần playtest trực quan.

## Giới hạn và lưu vết

- Dữ liệu 22 lượt ở `Save/RemainingScriptQA_20261218/`; mỗi lượt có `completion.marshal`, `messages.marshal`, `native.log`. Các thư mục `rock_kohi`, `rock_shylvie`, `rock_hakase` không có hậu tố `_v2` là thử nghiệm bằng harness cũ, **không** dùng để kết luận.
- Mê cung được đưa tới lối ra bằng QA để kiểm tra chuyển cảnh; chase được kiểm tra từ checkpoint sau đó. Không chấm độ khó, thao tác QTE, timing animation, bố cục camera, KUL, chất lượng âm thanh hay tương tác tùy chọn ở phòng kho/cửa hàng đá.
- Không sửa event, script sản xuất, vị trí map, Test Hub, save thật hoặc bản phát hành trong lượt đối chiếu này. Chỉ cập nhật báo cáo và cách đứng của công cụ QA trước event đá.
