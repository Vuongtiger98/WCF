# Review hai nhánh mì cay — 07/12/2026

**Kết quả:** Hai lựa chọn với Aira đi đúng nhánh, cùng tới tiệc, Hint ID 18 và Title. Đã sửa một lỗi thoại lặp trong cảnh Kohi và Shylvie cười Hải Quỳ. Chưa phát hiện crash hoặc màn hình đen chặn luồng chính. Chưa kiểm tra minigame.

## Phạm vi và bằng chứng

Chạy `Game.exe`/RGSS301 trong bản sao QA, từ New Game → Test Hub E004 → checkpoint xe bus → **Mua mì cay**. Đây là checkpoint sau phần mở đầu, không phải một lượt từ Silver Wing. Dữ liệu game và thứ tự script gốc được giữ trong bản sao; observer chỉ thêm một script trước Main. Điều khiển đi bộ và tương tác event dùng passability của game. Dùng chế độ hiện chữ ngay để chạy; không đánh giá nhịp chơi, FPS hoặc âm lượng.

| Case | Lựa chọn | Map đã đi qua | Kết quả |
|---|---|---|---|
| NOODLE-01 | Tin tưởng Aira | 069 → 010 → 020 → 019 (montage nguyên liệu) → 037 → 014 → 038 → 014 → 038 → 036 | Tới Title, Hint 18; sau free roam đã vào bếp rồi quay ra bằng cửa. |
| NOODLE-02 | Có cái nịt | 069 → 010 → 020 → 037 → 014 → 038 → 036 | Tới Title, Hint 18. |

Map037 dùng variant 47 ở cả hai case. Nhánh tin Aira có cảnh Aira chuẩn bị và nấu; nhánh từ chối có đoạn Hải Quỳ phân tích công thức và tự nấu. Map014 E025 đặt Self Switch A sau cảnh nấu. Ở free roam Map038, player `(14,21)` hiện đúng sprite Giáng sinh, có thể điều khiển, KUL opacity 0, BGM `wochristmas`; E002 Hải Quỳ được ẩn, Kohi, Shylvie, Leo và Hakase ở vị trí thường. Vào bếp rồi ra không khởi động lại cảnh nấu và vẫn tới ending. Các BGM quan sát được khi đi map: `bus` → `gag` → `smarket` ở nhánh tin Aira → `bedroom` → `WandererOffice` → `wochristmas` → `sad magic` ở Hint.

Trong các khung thoại của hai lượt trước sửa, không có khung vượt 4 dòng hoặc giới hạn 33/40 ký tự hiển thị sau khi bỏ escape code và đếm Unicode theo cụm dấu; face được gọi đều có file và index 0–7. Lượt sau sửa ghi 138/139 lần dừng thoại, không có lỗi observer về cửa sổ ra ngoài màn hình hoặc backdrop pop. Điều này không xác nhận mọi biểu cảm và mọi câu là lựa chọn nghệ thuật phù hợp.

## Lỗi đã sửa

**NOODLE-001 — Hai câu kể trùng ở cảnh cười.** Trước sửa, Map038 E001 page 3 chạy cả “Kohi và Shylvie nhìn Bully Quỳ…” và “Kohi và Shylvie nhìn Hải Quỳ…” liên tiếp trong cùng một lượt. Event đã có điều kiện Variable 50 để chọn CG 7 hoặc CG 6, nhưng tám command Show Text và dòng thoại ở hai nhánh để indent 0 nên đều chạy. Đã đặt indent 1 cho đúng hai khung thoại, giữ nguyên điều kiện, CG, vị trí event và các command khác. Đối chiếu bản map trước/sau bằng Marshal xác nhận **chỉ tám trường indent này thay đổi**.

Chạy lại: nhánh tin Aira chỉ hiện câu **Bully Quỳ** cùng CG 7; nhánh từ chối chỉ hiện câu **Hải Quỳ** cùng CG 6. Cả hai vẫn tới Hint 18 và Title. [Ảnh CG nhánh tin Aira](../../../Save/NoodleQA_20261207_visual_trust/captures/snow_rescue_cg.png).

## Nội dung và giới hạn cần lưu ý

- Map038 E118 vẫn hiện chữ `[ẢNH BÌNH STING 20 LÍT]` trong đoạn tặng Leo. [Danh mục tài nguyên](assets.md) đã ghi đây là placeholder vì chưa có ảnh. Cần asset và duyệt cách đưa ảnh vào cảnh; không thay bằng ảnh tự chọn trong lượt review.
- Đã đối chiếu hai nhánh và các đoạn chính với `GAME_SCRIPT_AI_COMPACT_V2.md` cùng `Mua Mi Cay Cho Leo.docx`. Bản game có nhiều câu rút gọn hoặc viết lại so với draft, ví dụ lời tự trấn an ở quán mì và đoạn nhắc mua Sting. Bộ so khớp nguyên văn đánh dấu 70 **khung thoại** chưa khớp đầy đủ vì xuống dòng, dấu câu và cách viết lại; đây không phải 70 lỗi hoặc bằng chứng thoại bịa. Writer cần duyệt nếu mục tiêu là khớp nguyên văn bản draft.
- Chưa chơi ném tuyết, chưa thử toàn bộ NPC/nhặt RAM, điện thoại, Save/Load và mọi cửa phòng phụ trong free roam. Đã kiểm tra riêng bếp vì đây là nơi route mì cay quay lại và từng có rủi ro sprite/ánh sáng. Chưa đánh giá âm thanh bằng tai hoặc thời gian trình chiếu CG bằng mắt ở tốc độ chơi bình thường.

## Lưu vết

Các bản sao và log nằm trong `Save/NoodleQA_20261207_fixed_refuse/` và `Save/NoodleQA_20261207_visual_trust/` (Git ignore). Ảnh [free roam trước khi vào bếp](../../../Save/NoodleQA_20261207_visual_trust/captures/free_roam_before_kitchen.png) chụp tại cửa bếp; [sau khi quay ra](../../../Save/NoodleQA_20261207_visual_trust/captures/free_roam_after_kitchen.png) cho thấy khu tiệc và NPC. Các ảnh `party_phase_*` chụp ngay lúc kích hoạt layer, khi màn hình còn đang tối, nên không dùng chúng để kết luận layer đã hiển thị hoàn chỉnh. Công cụ QA: `tools/qa_noodle_build.rb`, `tools/qa_noodle_native.rb`; bản vá tối thiểu: `tools/fix_noodle_snow_dialogue.rb`.

Nhóm kế tiếp theo [kế hoạch sau xe bus](post-bus-test-plan-2026-11-17.md): **hỏi Leo**, gồm ba cửa hàng ma pháp, cà phê và vũ khí. Các lỗi khám phá siêu thị ghi trong báo cáo cũ vẫn chưa được xử lý bởi lượt mì cay này.
