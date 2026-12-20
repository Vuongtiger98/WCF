# Review route bộ phá khóa — 17/12/2026

## Phạm vi và cách chạy

- Chạy `Game.exe` của bản sao QA cho bốn người nhận quà: Leo, Kohi, Shylvie, Hakase. Đi từ checkpoint xe bus trong Test Hub, qua siêu thị, chuẩn bị quà, tiệc, hậu truyện, đến ending. Không đi lại các phòng hoặc khám phá tương tác tùy chọn.
- Ghi log các cửa sổ thoại, event, map, nhánh, ending và lỗi runtime. Đối chiếu với `docs/kich ban/Route Bophakhoa.docx`; kịch bản compact chỉ dùng để tham khảo vì có thể trộn nội dung giữa các món quà.
- Bản QA bật thoại tức thời và bỏ qua thời gian chờ để rà nhánh. Vì vậy lượt này không kết luận về nhịp cảnh, nhạc, hiệu ứng nhìn thấy trong mọi khung hình, hay cảm giác điều khiển.
- Log cục bộ ở `Save/LockQA_20261217/t1` đến `t4`. Không thay đổi dữ liệu game trong lượt review này.

## Kết quả luồng

| Người nhận | Ending | Hint | Lỗi runtime |
|---|---|---:|---:|
| Leo | `ED_MKT_LOCK_LEO` | 14 | 0 |
| Kohi | `ED_MKT_LOCK_KOHI` | 15 | 0 |
| Shylvie | `ED_MKT_LOCK_SHYLVIE` | 16 | 0 |
| Hakase | `ED_MKT_LOCK_HAKASE` | 17 | 0 |

Cả bốn lượt chọn đúng người nhận ở tin nhắn nhóm, hoàn thành tiệc, mở ending riêng. Hậu truyện chính cũng đi đúng nhánh: Leo mở cửa phòng vệ sinh bị kẹt, Kohi nhận máy pha cà phê bù, Shylvie kéo theo nhóm đầu ổ khóa, Hakase bị hiểu nhầm là trộm khi thử phá khóa. Quét văn bản ghi được không phát hiện khung quá bốn dòng, dòng quá giới hạn ký tự, hoặc tên file face không tồn tại; phép quét này không đánh giá face có đúng người nói hay không.

## Sai lệch cần sửa hoặc chốt với writer

1. **Nghiêm trọng — cả bốn nhánh phát cùng cảnh quà máy ép cam của Shylvie.** Ở Map038 Event 7, đoạn sau cuộc gọi Alpha (từ command 3373, máy ép cam ở command 3396) phát không phụ thuộc người nhận. DOCX bộ phá khóa yêu cầu Leo nhận váy tầng màu bạc hà từ Kohi (đoạn 983–997), nhánh Kohi không có cảnh 11, Shylvie nhận đũa phép từ Hakase (998–1020), Hakase nhận thú bông Knuckles từ Leo (1021–1032). Đoạn máy ép cam MK25 xuất hiện trong DOCX của các món quà khác. Cần tách cảnh theo người nhận và giữ đúng trình tự từng nhánh.
2. **Nghiêm trọng — nhánh Kohi phát thêm các cảnh mà DOCX ghi không có.** Nguồn ghi rõ Kohi không có cảnh 10 và 12 (đoạn 959, 1034), cảnh 11 cũng ghi “Không có” (979). Runtime vẫn phát cuộc gọi Alpha, cảnh máy ép cam và phần chia tay chung trước hậu truyện. Hậu truyện Kohi tự giải thích Silver Wing gọi muộn hơn, nên việc đặt cuộc gọi ở tiệc còn làm sai thời điểm. Cần đối chiếu lại timeline với writer trước khi chuyển lời gọi.
3. **Sai face người nói — cuộc gọi Alpha dùng face Hải Quỳ.** Map038 Event 7, command 3319 trở đi: câu “Omega D-13! Có chuyện lớn!!” và các câu Alpha tiếp theo hiện `HaiQuy_Giangsinh_Emote` trong cửa sổ thoại thường. DOCX yêu cầu trình bày như cuộc gọi/tin nhắn Alpha. Ít nhất cần sửa face/speaker; cách hiện giao diện điện thoại nên theo hệ thống cutscene hiện hành.
4. **Nội dung cảnh siêu thị khác DOCX.** Map019 Event 36 chỉ hiện lời xem món quà, giảm giá và tính tiền. Các đoạn đối thoại giữa Hải Quỳ và Bully Quỳ, lấy bộ phá khóa ở kệ và chọn giấy gói quà theo người nhận trong cảnh 5 (Leo 443–459; Kohi 461–477; Shylvie 480–498; Hakase 500–517) không xuất hiện trên đường chạy này. Cần kiểm tra chúng là tương tác tùy chọn còn tồn tại hay đã bị lược; nếu chủ ý lược, writer cần duyệt vì chúng chứa tính cách và chi tiết từng người nhận.
5. **Thiếu hai câu suy nghĩ ở nhánh Shylvie.** Đoạn chuẩn bị quà Map037 Event 1 đi từ “Shylvie có cần nó không?” tới “Biểu cảm Shylvie khi ấy sẽ ra sao?”, bỏ “Shylvie sẽ nghĩ gì khi nhìn thấy món quà này?” và “Shylvie sẽ thích nó chứ?” (DOCX 564–565).

## Lưu ý về nguồn

DOCX có ít nhất hai lỗi sao chép: đoạn 422 gọi món được chọn là “Khăn Len”; đoạn 473 trong nhánh Kohi lại hỏi “Nhỡ đâu Leo cần”. Không dùng hai chỗ này để sửa game nguyên văn. Các chỉ dẫn sân khấu trong DOCX chưa được kết luận đúng/sai chỉ từ log thoại; cần playtest trực quan khi sửa các cảnh liên quan.
