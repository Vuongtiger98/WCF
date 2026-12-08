# Review các route còn lại sau xe bus — 07/12/2026

**Kết quả:** Đã chạy hết các nhóm còn lại trong [ma trận 29 kịch bản](post-bus-test-plan-2026-11-17.md): 3 nhánh hỏi Leo, 4 nhánh chọn đá, 2 sách Atlantis, nhánh gặp chủ tiệm trước, tuyến phòng kho/ký ức tới cửa chase và đoạn sau chase tới Title. Tìm và sửa hai lỗi chặn luồng: Map056 không đi được hai cửa hàng và Map034 mở màn hình Save giữa cutscene. Các lượt chạy lại đã qua điểm từng bị chặn. Kết quả này không bao gồm gameplay mê cung, chase/QTE và minigame.

## Cách kiểm tra

Tất cả lượt dùng `Game.exe`/RGSS301 trong bản sao `Save/*QA_20261207*`, bắt đầu từ New Game → Test Hub E004 → checkpoint xe bus. Observer chỉ chèn trước Main của bản sao. Điều khiển đi bộ, tương tác và chọn choice dựa trên passability/event thực tế; không sửa vị trí event sản xuất. Chế độ hiện chữ ngay dùng để tiết kiệm thời gian, vì vậy không đo FPS, tốc độ trình chiếu bình thường hoặc âm lượng. Các bản sao ghi `completion.marshal`, `messages.marshal`, `states.marshal`, `native.log` và hash nguồn ban đầu.

| Nhóm | Case hoàn tất | Map đã đi qua và kết quả |
|---|---:|---|
| Leo — cà phê/Kohi | 1 | 069→010→013→056→058→037→038→036→Title; Hint 22. |
| Leo — vũ khí/Shylvie | 1 | 069→010→013→056→059→037→038→036→Title; Hint 23. |
| Leo — ma pháp/Hakase | 1 | 069→010→013→056→057→037→038→036→Title; Hint 24. |
| Đá — Leo/Kohi/Shylvie/Hakase | 4 | Mỗi case 069→010→013→064→037→038→066→067→036→Title; đúng bốn lựa chọn đá, Hint 25/26/27/28. |
| Sách dịch chuyển | 1 | 069→010→022→021→023→037→038→050→036→Title; sách V31=2, Hint 19. |
| Sách Ma Vương | 1 | 069→010→022→021→023→037→038→052→036→Title; sách V31=1, Hint 20. |
| Chủ tiệm trước | 1 | 069→010→022→021→023→053→054→055→036→Title; nói chuyện chủ tiệm ba lần, Hint 21. |
| Phòng kho → cửa chase | 1 | 069→010→022→026→024→028→034→029. Tương tác cửa kho, ảnh gia đình và tủ chìa khóa đúng thứ tự; bật đèn, đọc hai nhật ký và thư, trả quyền đi trên `falling_path`. **Chỉ vị trí gần lối ra Map028 được giả lập** để bỏ gameplay mê cung; event lối ra và Map034 chạy thật. |
| Sau chase → ending | 1 | Test Hub E014 checkpoint hậu chase → 025→035→036→Title; Hint 1. Đây là state checkpoint, không phải bằng chứng vượt QTE. |

Các lượt Leo/đá có đúng người nhận và Hint tương ứng theo biến nhánh. Map057, 058, 064 và 023 trả quyền khám phá trước khi chọn món. Map038 của các route Leo/đá trả player ở `(14,21)`, hiện sprite, KUL opacity 0 và vào được event bắt đầu bữa tiệc; hai nhánh sách cũng cần bấm **Bắt đầu bữa tiệc** tại E005 trước khi E119/E120 chạy. Map059 hiện là một cutscene liên tục rồi chuyển Map037, không có khoảng free roam như bản kế hoạch test ghi; cần người làm nội dung xác nhận đây là thiết kế mong muốn hay cần chuyển sang tương tác tự do.

Tổng 2.800 lần dừng thoại trong 12 lượt hoàn tất ở bảng trên. Quét nội dung thực sự đã hiển thị sau khi bỏ escape code và đếm cụm ký tự Unicode: không có khung quá 4 dòng, không có dòng vượt 33 ký tự khi có face hoặc 40 khi không có face, không thiếu file face cục bộ. Observer không ghi cửa sổ thoại ra ngoài màn hình ở các lượt này. Đây là kiểm tra kỹ thuật; tính chính xác câu chữ/biểu cảm so với draft và bố cục động vẫn cần writer/playtester duyệt.

## Lỗi đã sửa và chạy lại

**LEO-001 — Map056 E001 page 1: hai lựa chọn bị kẹt.** Các điều kiện V55=2 (vũ khí) và V55=3 (ma pháp) nằm bên trong điều kiện V55=1 (cà phê), nên sau khi chọn chỉ lặp về đầu event và không chuyển map. Đã sửa indent/Else thành chuỗi rẽ nhánh loại trừ, giữ nguyên nội dung và vị trí event. Cả ba lựa chọn đã chạy từ bus tới đúng cửa hàng, chuẩn bị, tiệc, Hint và Title. Bản vá có guard: `tools/fix_leo_shop_branch.rb`.

**ATL-001 — Map034 E001 page 1: tự mở màn hình Save.** Sau Fade In/balloon đầu cảnh, event có command 352 `Open Save Screen` trước 11 câu thoại clone. Lượt QA đứng ở Scene_Save, chưa hề tới thoại vòng vây. Đã xóa đúng command này, không đổi tọa độ, page hoặc command khác. Chạy lại từ bus → phòng kho → ký ức → event lối ra mê cung → vòng vây → Map029, không còn dừng ở Save. Bản vá có guard: `tools/fix_atlantis_encirclement_save.rb`.

## Những việc còn cần theo dõi

- [MKT-001 và MKT-002](open-issues.md) trong lượt siêu thị trước vẫn chưa sửa: cửa ra Map063 và NPC thu ngân Map019. Chúng không chặn 16 tuyến quà chính đã chạy nhưng là lỗi khám phá còn mở.
- Cần chốt thiết kế Map059: cutscene hiện tại có chủ ý hay cửa hàng vũ khí phải được free roam/chọn khiên bằng tương tác như hai cửa hàng Leo khác. Không tự đổi kịch bản trong lượt review.
- Các asset/placeholder ở [open issues](open-issues.md) vẫn cần người phụ trách cung cấp/duyệt. Kết quả tới Title không chứng minh hình tĩnh cuối đã là artwork cuối cùng.
- Chưa playtest bằng tay cơ chế mê cung, chase/QTE, ném tuyết, các phòng phụ của mọi route, save/load, điện thoại, thời lượng CG, bố cục camera và âm thanh bằng tai. Không dùng lượt giả lập lối ra hoặc checkpoint hậu chase để kết luận gameplay đã đạt.

## Lưu vết

Case đạt: `Save/LeoQA_20261207_{cafe,weapon,magic}_v2`, `Save/ShyQA_20261207_{leo,kohi,shylvie,hakase}`, `Save/AtlQA_20261207_{teleport_v2,demon_v2,owner}`, `Save/StorageQA_20261207_v2`, `Save/PostChaseQA_20261207`. Các case v1 Atlas trước khi bộ QA biết bấm bắt đầu tiệc và case storage trước khi bỏ Save được giữ làm bằng chứng chẩn đoán, **không** tính là game pass. Bộ QA nằm trong `tools/qa_{leo,shy,atlantis,storage,postchase}_*`; `tools/qa_route_text_scan.rb` quét thoại đã ghi.

Không cập nhật test web app, không thay Test Hub hay vị trí event nào trong lượt này. Chưa commit/push/release các thay đổi workspace.
