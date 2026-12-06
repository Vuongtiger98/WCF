# Rà lỗi và xung đột script — 30/10/2026

Đối chiếu 222 slot runtime, export, token Ruby và các method được định nghĩa lại. Nhiều script cùng chạm một method chỉ là điểm cần review; không tự động coi mọi alias chain là lỗi.

## Invaders — thanh máu boss, 06/12/2026

Trong event boss, HUD hiển thị thanh HP đỏ sát đáy trên nền mờ nhẹ, tên **Anemate** cho alien0 hoặc **Locktopus** cho alien3, và số HP hiện tại/tối đa. Dòng hướng dẫn phím đầu trận được ẩn khi thanh boss xuất hiện để tránh chồng chữ; HUD thường và màn hình thua giữ nguyên. Thanh biến mất ngoài trận boss hoặc khi người chơi thua. Chỉ vẽ lại khi HP hay trạng thái HUD thay đổi, không tạo bitmap mới mỗi frame. Kiểm tra renderer RGSS cho cả hai tên, HP đầy/nửa và trạng thái không có boss: sáu điều kiện đạt; đã nhìn ảnh chụp sau khi giảm độ đậm nền.

## Invaders — hướng bay của đạn elazor, 06/12/2026

Ảnh `elazor.png` có đầu sáng ở phía dưới. `Sprite_PatternBullet` xoay ảnh `elazor` theo vector vận tốc; đạn tròn dùng ảnh khác giữ nguyên. `Sprite_ELazor` xoay theo độ dời thực tế mỗi frame, bao gồm lúc chuyển từ bay thẳng qua tạm dừng sang bám theo tàu. Không đổi vận tốc, hitbox hay đường đạn. Ảnh chụp renderer RGSS xác nhận đầu đạn đúng hướng xuống, phải, trái, chéo và lên; nhánh bám theo và đạn chéo kiểu cũ cũng đúng góc.

## Invaders — boss alien0 phân thân, 06/12/2026

Thêm event thứ bảy vào lịch xuất hiện bình thường và selector của Test Hub E044; không sửa map hoặc vị trí event. Boss alien0 có **500 HP**, hình lớn hơn và luôn nhận sát thương. Bốn mức sức mạnh: HP 500–376 tạo ngẫu nhiên 2–3 phân thân, mỗi con 3 HP; 375–251 tạo 3–4 con, 4 HP; 250–126 tạo 4–5 con, 5 HP; 125–1 tạo 5–6 con, 6 HP. Qua mỗi ngưỡng 375/250/125, boss vỡ một mảng sprite, lóe sáng và phát tia sáng màu; mảng thứ tư vỡ ở 50 HP. Phân thân bay tới các neo được chọn theo kiểu chiêu rồi orbit quanh neo; mỗi mức tăng tốc bay, tốc độ lao và tốc độ đạn. Bốn kiểu tấn công xoay vòng: quạt giao nhau, rèm từ vị trí từng phân thân, lao tới vị trí người chơi đã khóa, và nhập lại boss để tăng số vòng đạn. Diệt phân thân trước lượt bắn/nhập làm yếu chính đợt đó; không dùng cơ chế alien0 thường tự chia hai khi chết hoặc va tàu làm phân thân biến mất. Phân thân còn lại bay về boss và mờ đi lúc hết đợt, sau đó chờ đạn bay khỏi màn hình mới tạo đợt mới. Khi boss bị hạ, đạn cũ mờ dần và không còn gây sát thương; nuke vẫn khóa như mọi event.

Ở bản 180 HP ban đầu, kiểm tra RGSS ngắn đạt 15 điều kiện: quạt đầu giảm từ 13 xuống 9 viên khi hạ một phân thân, đủ bốn kiểu tấn công hoàn thành, trần đạn 150 không bị vượt (đỉnh quan sát 64), boss chết không chia đôi và event kết thúc. Đây là kiểm tra logic runtime, chưa thay cho playtest cảm giác né/bắn bằng tay.

Lượt sau ở bản 180 HP kiểm tra thêm 25 điều kiện RGSS cho ba khoảng số phân thân ngẫu nhiên, hai mức tăng tốc, bốn mốc vỡ và chu kỳ đủ bốn chiêu ở HP thấp. Ảnh chụp renderer cho thấy vết mất mảnh trên boss. Bản 500 HP mới đạt 94 điều kiện RGSS cho bốn mức số lượng/HP phân thân, tăng tốc bay/đạn, mốc vỡ và tia sáng chuyển pha, cùng đủ bốn chiêu ở mức cuối; đỉnh đạn trong lượt này là 110/150. Chưa đánh giá độ khó bằng chơi tay.

## Invaders — kết thúc đợt đạn boss alien3, 06/12/2026

Chuyển pha cũ xóa toàn bộ đạn khi vào pha tấn công và bỏ các phát bắn hẹn giờ khi đổi pha theo cả hai hướng. Boss giờ ngừng tạo chiêu mới, hoàn tất các phát đã hẹn, để đạn hiện có bay ra khỏi màn hình, rồi mới bắt đầu pha tiếp. Trong lúc chờ, boss bay chậm về giữa phía trên; không dùng flash chuyển pha và rút khoảng nghỉ trước đợt tiếp xuống 24 frame. Khi boss chết, các lệnh hẹn giờ vẫn được hủy như trước. Kiểm tra RGSS ngắn đạt 14 điều kiện; hai lượt chờ mẫu là 189 và 188 frame. Chưa đánh giá cảm giác chơi bằng tay.

## Invaders — animation alien1, alien3, alien4, 06/12/2026

Ba alien dùng các frame 50×50 tạo từ ảnh gốc và lưu trong Cache: alien1 vỗ cánh và động hai tai; alien3 nâng hai xúc tu ngoài và hai tai; alien4 giật tai, chỏm tóc và vẫy đuôi. Alien4 có bộ frame riêng cho trạng thái khiên, nên hình khiên không mất khi đổi tư thế. Boss alien3 tạo bốn frame từ mỗi mốc ảnh đã vỡ, đổi frame mà vẫn giữ phần đã mất; bitmap của mốc cũ được giải phóng. Các event Pháo hoa, Boss xoắn ốc và Vòng vây chém cũng cập nhật animation dù chúng điều khiển chuyển động riêng. Vùng ảnh và hitbox vẫn 50×50.

Lượt sửa tiếp theo đã chụp các pose bằng renderer RGSS thật: cách cũ di chuyển từng mảng chữ nhật khiến tai, cánh, xúc tu và đuôi trông tách rời. Frame mới uốn liên tục các cột hoặc hàng pixel của cả sprite, giữ phần gốc dính với thân. Alien2 lúc niệm buff cũng dùng cùng cách uốn cánh. Mục tiêu alien2 của event Pháo hoa trước đây bị loại khỏi hệ thống buff nên đứng yên; nay có nhịp cánh riêng mà không phát buff. Kiểm tra runtime event Pháo hoa trong 50 frame ghi nhận cả alien0, alien1, alien2, alien3 đều đổi qua bốn bitmap. Alien0 trong event Sóng vẫn dùng lời gọi animation riêng của Sóng; alien1 trong Vòng vây chém cũng vậy. Đã quan sát ảnh chụp native của toàn bộ pose; chưa đánh giá nhịp chuyển động bằng chơi tay.

## Invaders — event Sóng, 06/12/2026

Alien0 của event Sóng xoay 90° để đầu hướng sang trái. Mỗi lần chơi tạo mới đường đi gồm các điểm cua ngẫu nhiên cách nhau 180–270 frame; nội suy mượt và giới hạn dịch tâm 25 px giữa hai cột. Khe thô giảm từ 220 xuống 120 px trong 20 giây đầu, sau đó giữ hẹp cho phần còn lại. Alien trong cột cách nhau 40 px thay vì 24 px; cột mới cách cột trước khoảng 40 px nhờ nhịp sinh tự điều chỉnh theo tốc độ. Sóng tăng từ 2,4 lên tối đa khoảng 8,9 px/frame trong 36 giây, rồi ngừng sinh và chờ cột cuối ra khỏi màn hình mới tính thắng. Va chạm dùng vùng gần với ảnh alien và hitbox tàu, mỗi frame chỉ xử lý một lần trúng; không có knockback. Kiểm tra tĩnh 100 đường ngẫu nhiên cho thấy 100 đường khác nhau, khe nhìn thấy tối thiểu khoảng 70 px và hành lang cho tâm hitbox thường tối thiểu khoảng 33 px. Chưa playtest theo yêu cầu người dùng.

## Invaders — alien0 co duỗi kiểu sứa, 06/12/2026

Alien0 có bốn tư thế tạo từ ảnh gốc và lưu trong Cache: thân dưới co rồi mở, hai cánh nhỏ nhấp theo. Frame vẫn giữ kích thước 50×50 và được dùng cho alien0 thường, bản mini, mục tiêu Pháo hoa và các mảnh trong event Sóng. Alien0 thường có tốc độ tiến biến thiên nhẹ theo cùng chu kỳ co duỗi; các mảnh Sóng giữ tốc độ theo thiết kế event để không phá cấu trúc lối đi. Chỉ kiểm tra cú pháp và đồng bộ script runtime; chưa playtest theo yêu cầu người dùng.

## Invaders — lớp vẽ beam, 06/12/2026

Beam Tia xuyên cấp 6 đổi từ z=150 xuống z=-1, nằm sau tàu z=0 nhưng trước nền z=-2. Vùng trúng đích, vị trí và sát thương không đổi. Chỉ kiểm tra cú pháp và đồng bộ script runtime; chưa playtest theo yêu cầu người dùng.

## Invaders — nhịp bắn Tia xuyên cấp 1–5, 06/12/2026

Tia xuyên cấp 1–5 có thời gian chờ riêng tính từ vị trí tàu tới mép trên theo tốc độ 8 px/frame (tăng từ 4 px/frame ngày 06/12), cộng biên 64 px mà `Sprite_Lazor#out_of_bounds?` dùng để xóa đạn. Khi giữ Z, viên mới chỉ bắn sau thời gian này và sau khi không còn viên Tia xuyên cũ trên màn hình; tăng tốc bay cũng làm nhịp bắn gần gấp đôi nhưng vẫn chỉ có một viên trên màn hình. Tia laser thường, Cầu laser và cách bật/tắt beam Tia xuyên cấp 6 giữ nhịp cũ. Bộ đếm được khởi tạo lại khi chơi lại. Chỉ kiểm tra cú pháp và đồng bộ script runtime; chưa playtest theo yêu cầu người dùng.

## Invaders — event Pháo hoa, 03/12/2026

Bốn mục tiêu có 24 HP mỗi con, phóng ngòi sáng cách nhau 18 frame; sau 24 frame, mỗi ngòi nở thành vòng đạn có màu riêng và chừa một khe hướng xuống. Sau mỗi 6 giây, số hướng đạn tăng qua các mức 12/14/15/16 và chu kỳ bắn rút từ 80 xuống 72/64/56 frame; mỗi vòng bỏ một hướng để khe né vẫn nhìn rõ. Mục tiêu chặn đạn vẫn giữ 5 HP. Sprite của event không còn bắn đạn mặc định ngoài pattern này. Khi một mục tiêu bị hạ, nó tạo 12 tia sáng không gây sát thương và ngừng phát đạn; không sinh thêm bản mini hay vật phẩm xấu. Hạ cả bốn vẫn là điều kiện thắng; đạn còn trên màn hình được dọn khi kết thúc. Chưa playtest theo yêu cầu người dùng.

## Invaders — rèm chéo nhiều hàng, 03/12/2026

Mỗi lượt rèm chéo giờ phát ba hàng khi boss trên 300 HP và bốn hàng ở hai mức máu thấp hơn, cách nhau 20/18/16 frame. Các hàng cùng chiều chéo trong một lượt; lượt sau đổi chiều. Nửa khe trống giảm từ 58 xuống 50 rồi 42 px, còn tâm khe dịch tối đa 1,875 px/frame để tàu giữ Shift vẫn có thể bám theo. Hàng kế tiếp chỉ phát khi còn chỗ trong ngân sách 120 đạn; nếu đầy sẽ chờ thêm bốn frame thay vì bị bỏ. Hàng đang chờ được xóa khi đổi lượt hoặc kết thúc event. Chưa chạy playtest theo yêu cầu người dùng.

## Invaders — bốn kiểu đạn có từ đầu, 03/12/2026

Chuỗi bắn của boss chạy hai cánh → vòng khuyết → rèm chéo → xoắn kép rồi lặp, ngay từ 500 HP. Lượt 8 giây đạn thưa phát mỗi 105 frame, lượt 9 giây đạn dày phát mỗi 75 frame; thứ tự vẫn tiếp nối khi đổi lượt. Mốc 300/100 HP chỉ tăng số viên trong mỗi quạt/vòng/rèm/xoắn và tốc độ bay, không mở khóa hay thay kiểu bắn. Đợt bắn trễ giữ mức tăng ở lúc khởi phát cặp để hai phần khớp nhau. Giữ giới hạn 120 đạn trên màn hình và quyền gây sát thương cho boss trong cả hai lượt. Chưa chạy playtest theo yêu cầu người dùng.

## Invaders — bốn kiểu đạn boss, 03/12/2026

Đã thay các đợt quạt đơn giản của boss bằng quạt từ hai cánh bắn lệch 18 frame; cặp vòng khuyết với vòng chậm rồi vòng nhanh lệch góc 18 frame; rèm chéo đổi hướng với khe dịch chuyển; và xoắn kép, trong đó bóng mờ từ vị trí cũ bắn ngược chiều sau 24 frame. Bóng mờ chụp sprite hiện có tại lúc xuất hiện, sở hữu bitmap riêng và tự giải phóng sau 60 frame. Các đợt theo thứ tự có chủ đích, không rải góc ngẫu nhiên; cặp đạn chỉ bắt đầu nếu còn chỗ trong giới hạn 120 đạn. Các phát sinh trễ được hủy khi đổi lượt hoặc boss bị hạ.

Mô tả phân kiểu theo máu ở bản 03/12 trước đó đã được thay bằng chuỗi bốn kiểu dùng từ đầu ở mục trên. Lượt tấn công vẫn có các cơ hội bắn boss; boss nhận sát thương cả khi đạn dày. Thử tại Map069 E44 → Boss xoắn ốc.

## Invaders — impact trúng boss, 03/12/2026

Đã bỏ SE lặp ở mỗi lần đạn gây sát thương cho boss xoắn ốc. Enemy thường vẫn dùng hiệu ứng cũ; cú hạ boss vẫn dùng tiếng hạ địch một lần. Trúng boss tạo chớp đỏ ngắn và hai hạt đỏ nhỏ bay theo hướng ngẫu nhiên quanh thân. Hạt dùng chung một bitmap 3×3, tối đa 20 sprite đang sống và một đợt impact mỗi ba frame; bitmap được giải phóng khi rời minigame hoặc chơi lại. Chưa chạy playtest theo yêu cầu người dùng.

## Invaders — boss luân phiên tấn công và né tránh, 02/12/2026

Boss xoắn ốc có **500 HP** và luân phiên 8 giây tấn công, 9 giây đạn dày để tập trung né. Trong lượt tấn công, boss bay qua ba điểm ở nửa trên; trong lượt né, boss vẫn di chuyển và nhận sát thương, nên người chơi có thể chọn né an toàn hoặc mạo hiểm bám bắn. Không có khiên hay trạng thái miễn sát thương. Chuỗi kiểu đạn và mức tăng theo HP hiện được mô tả ở mục đầu. Qua ba đợt, đạn boss được xóa cùng chớp chuyển pha và boss khựng 60 frame. Chỉ bắn hết HP mới kết thúc event.

Vị trí boss chỉ do bộ điều khiển pha cập nhật trước khi xử lý va chạm; bỏ di chuyển và bắn kiểu `alien3` thường của riêng boss này, đồng thời không tạo thêm đạn orbit mặc định. Giữ xử lý đẩy tàu khỏi vùng spawn, va chạm thân boss, các mốc vỡ sprite và nổ cuối. Không ép tàu tới vị trí cố định; giới hạn 120 đạn boss đang tồn tại. **Chưa chạy playtest hoặc kiểm thử gameplay theo yêu cầu người dùng**; thử tại Map069 E44 → Boss xoắn ốc.

## Invaders — boss vỡ dần khi mất máu, 02/12/2026

Ở bản 02/12, Boss xoắn ốc chưa có thanh máu. Với tổng 500 HP, tại 400/300/200/100 HP, một mảnh của ảnh `alien3` tách khỏi thân, bay đi và phần tương ứng biến mất trên sprite. Khi hết HP, các phần còn lại văng ra theo nhiều hướng cùng hạt đỏ và hiệu ứng nổ lớn. Mọi hình được cắt/vẽ khi chạy từ ảnh boss hiện có; các event và enemy khác giữ nguyên. Bitmap ảnh nguồn trong cache không bị sửa; các bitmap tạo riêng được giải phóng khi mảnh kết thúc, boss bị hạ, hoặc thoát minigame. Thanh máu được thêm ở mục cập nhật 06/12 phía trên.

Trước khi thay đổi nhịp boss ở trên, native RGSS đã kiểm tra bốn ngưỡng, cú bắn thật đi qua xử lý sát thương, sprite mất pixel, mảnh bay ra, vụ nổ cuối, giải phóng bitmap và hồi quy sáu event: **829 kiểm tra đạt ở bản cũ**. Ảnh chụp ở `Save/InvadersBossVisualQA_20261202/native3/captures/` cho thấy các mảnh và hạt đỏ tách khỏi boss sau 8–20 frame.

## Invaders — vị trí spawn và va chạm boss, 02/12/2026

Nhánh `update_enemies` đang chạy trước đây gọi `handle_enemy_death` khi tàu chạm bất kỳ enemy nào, kể cả boss 100 HP. Đã sửa cả hai định nghĩa tương ứng trong slot 199: khi chạm boss xoắn ốc, tàu chịu một sát thương theo cooldown chung và được đẩy ra; boss giữ nguyên HP, sprite, event và điểm. Đạn của người chơi vẫn phải làm boss hết HP mới thắng.

Lúc bắt đầu boss hoặc đội hình Pháo hoa, slot 200 kiểm tra kích thước sprite mới và vị trí tàu. Tàu chỉ được đẩy xuống ngoài sprite nếu đang chồng lên vùng spawn; nếu đã an toàn thì giữ nguyên tọa độ. Mưa, hố trọng lực không ép tàu tới điểm cố định. Vòng vây chém vẫn đặt tàu vào giữa vòng theo cơ chế arena có sẵn từ trước.

Native RGSS kiểm tra spawn chồng boss/blocker, spawn ở vị trí an toàn, chạm boss sau khi bắt đầu, HP/điểm/tác dụng cooldown, cùng hồi quy các event khác: **816 kiểm tra đạt** trong `Save/InvadersBossContactQA_20261202/`.

## Invaders — sửa hình ảnh hố trọng lực và khe né mưa, 02/12/2026

- Hố trọng lực vẫn sinh vật thể ngoài bốn mép, xoay một vòng vào tâm, đọng lại rồi hất ra; lực hút nhỏ và dừng hẳn khi hất. Đạn `orbit_bullet` trở về tỷ lệ 1,0 và quái `alien0`–`alien3` về 0,72 như bản trước. Sửa phép chọn ảnh từng con: trước đây điều kiện mỗi con thứ tư kết hợp `index % 4` khiến toàn bộ quái đều là `alien3`. Khi Shift, dấu hitbox luôn lấy lớp vẽ hiện tại của tàu cộng 5, kể cả lúc tàu được đưa lên trước lõi.
- Bỏ toàn bộ pha intro riêng của mưa và hố trọng lực theo yêu cầu 02/12. Đợt mưa đầu bắt đầu ngay, sinh sát mép trên và không có thời gian chờ riêng; lõi trọng lực xuất hiện ở kích thước hoạt động và pha hút bắt đầu ngay. Vẫn giữ thời gian chuẩn bị dọn địch/đạn từ gameplay trước và cảnh báo trong đòn chém, vì chúng không phải intro. Mưa gồm các rèm đạn lệch thời điểm với hai khe được tính tại độ cao điều khiển, xen quạt đạn chẵn ngắm vị trí tàu lúc phát. Vị trí khe, nguồn quạt và gió thay đổi theo từng chu kỳ; mỗi viên giữ quỹ đạo đọc được. Tốc độ tăng vừa phải từ đầu tới cuối, cuối mỗi chu kỳ có nhịp nghỉ. Không thêm PNG.
- [Sparen A1](https://sparen.github.io/ph3tutorials/ddsga1.html) giải thích quan hệ tốc độ/nhịp phát; [A2](https://sparen.github.io/ph3tutorials/ddsga2.html) phân biệt góc ngẫu nhiên và ngắm; [A3](https://sparen.github.io/ph3tutorials/ddsga3.html) mô tả khe của quạt chẵn; [A4](https://sparen.github.io/ph3tutorials/ddsga4.html) mô tả khoảng trống theo không gian và thời gian. A5–A6 mới có tên trong mục lục, chưa có nội dung xuất bản.
- Native RGSS kiểm tra sprite/focus Z, đủ bốn ảnh quái, kích thước, vào thẳng pha hoạt động, khe của nhiều chu kỳ và quạt, năm seed điều khiển bằng phím giả lập, Hub, cleanup/retry và bốn event còn lại. Bằng chứng tại `Save/InvadersNoIntroQA_20261202/`; đây không thay thế cảm giác chơi bằng tay.

## Invaders — lịch sử bản mưa ngẫu nhiên, 01/12/2026

**Lịch sử, không còn là gameplay hiện tại.**

Theo chỉnh hướng mới của tác giả, đã bỏ trường tròn giới hạn tàu, lõi gây sát thương và hai luồng cố định của bản trước. Hố hiện cho tàu di chuyển toàn màn hình, không tự lướt/teleport về một vị trí bắt buộc.

- Vật thể sinh tại điểm ngẫu nhiên trên chu vi hình chữ nhật nằm **ngoài màn hình 48 px**, phủ đủ bốn cạnh. Mỗi vật thể có thời gian bay riêng 180–240 frame sau báo xuất hiện 20 frame; góc tăng đúng một vòng, bán kính giảm về 0. Quái nhỏ vẫn xen với đạn bằng art có sẵn.
- Vật thể đến tâm **nằm lại**, gom thành cụm nhỏ và ngừng gây sát thương. Không hủy chúng khi chạm tâm. Mắt bão bán kính 46 px bảo vệ tàu trước vật thể đang bị hút; không có va chạm lõi. Người chơi được vẽ trên cụm vật thể để vẫn nhìn thấy tàu.
- Lực hút giảm còn 0,10–0,16 px/frame; lúc gom là 0,10. Sau 12 giây hoạt động có 2,5 giây gom, báo trước 60 frame cuối rồi hất vật thể ra xung quanh. **Ngay khi vào pha hất, lực hút và phần dư tọa độ về 0**. Cùng các sprite đã gom được chuyển thành vật thể bay ra, có trễ ngắn lệch nhau; mắt bão hết bảo vệ trong pha này. Hết vật thể mới hoàn thành, có chặn thời gian hữu hạn.

Mưa cà phê bỏ lưới hàng/cột và các hành lang trống đặt sẵn. Giữ sprite quỷ đỏ, thu theo từng lớp để vẫn đọc được khe né. Ba lớp tương tác: hạt rải có vị trí/thời điểm jitter; quạt chẵn/lẻ ngắm vị trí đã ghi nhận của tàu, chồng hai tốc độ và lệch nhịp; chùm chéo từ hai mép. Hướng gió thay đổi liên tục, các viên có gia tốc/góc cong nhỏ; tần suất phát và tốc độ tăng theo tiến độ. Chỉ chọn ngẫu nhiên khi sinh cụm/viên, không đổi vận tốc hỗn loạn mỗi frame. Ngân sách 300 sprite; nếu thiếu chỗ thì trì hoãn nguyên cụm, không cắt đạn đang bay.

Cách phối quạt/chùm nhiều tốc độ dựa trên [Sparen A3](https://sparen.github.io/ph3tutorials/ddsga3.html); phối nhiều nguồn và lệch thời điểm dựa trên [A4](https://sparen.github.io/ph3tutorials/ddsga4.html). Đây là thiết kế áp dụng riêng cho WCF, không chép pattern hay coi tài liệu là thang đo khách quan cho độ khó Touhou.

**E44 Test Hub** mở selector tám dòng: đủ Pháo hoa, Boss xoắn ốc, Mưa cà phê, Sóng, Vòng vây chém, Hố trọng lực, Minigame đầy đủ và Quay lại. Mỗi loại thử vào nhanh, X hủy, A thoát minigame; chỉ lưu lựa chọn tạm tại Map069, khôi phục điểm/kỷ lục khi thoát. Chỉ danh sách lệnh page của E44 đổi; toàn bộ vị trí, graphic, walk/step, điều kiện page và 41 event khác giữ nguyên. Bốn pattern cũ không thay đổi.

**350 kiểm tra native RGSS đạt** trong fixture: sinh ngoài đủ bốn mép, xoay đúng một vòng, giữ nguyên vật thể ở tâm/hất ra, mắt bão, hút nhẹ và hết hút ngay ở pha hất, đời sống hữu hạn, ba lớp mưa, tăng tốc, seed ngẫu nhiên/tái hiện, chết/retry/cleanup, toàn bộ sáu lựa chọn Hub và khôi phục điểm. Đã kiểm tra vật thể bay ra thật sự gây sát thương nếu tàu vẫn đứng trong mắt bão, và dùng handler X của menu thật. Lượt đo seed 4107: mưa phát 253 hạt rải +216 viên quạt +42 viên chéo, đỉnh 168 sprite; tốc độ trung bình mẫu đầu/cuối khoảng 2,62→3,97 px/frame. Bot hướng/Shift với HP và va chạm thật hoàn thành mưa còn 6/10 khiên, hố còn 10/10. Các số này là bằng chứng runtime có điều khiển giả lập, không phải chứng nhận độ khó hoặc FPS khi chơi tay. Log/ảnh/scope: `Save/InvadersStormQA_20261201/`.

## Invaders — lịch sử bản hai luồng và mưa xếp hàng, 01/12/2026

Đã triển khai hai event sống sót theo duyệt mới. Bốn event Pháo hoa, Boss xoắn, Sóng và Vòng vây chém giữ nguyên các khối đội hình/pattern/cảnh báo và position-sync từ snapshot trước lượt này. Những mục nghiên cứu bên dưới ghi lại lịch sử; mô tả cốc/giọt tích tụ và đạn trọng lực ngẫu nhiên không còn là gameplay hiện tại.

| Event | Mục tiêu và thao tác hiện tại |
|---|---|
| Mưa cà phê (`:coffee_drop`, giữ ID để không phá lời gọi cũ) | Sống sót tới khi mưa tạnh. Bỏ cốc/thành cốc và teleport vào cốc. Dùng nguyên `alien2.png` làm đạn, không tạo hình giọt mới, không có cast/buff của quỷ đỏ thường. Ba đoạn mưa thẳng, nghiêng phải, nghiêng trái có các khoảng trống dịch chuyển. Mỗi hàng có báo trước 36 frame, giọt bay theo hướng cố định của hàng đó; có vệt nâu và loang ở đáy. Không sinh khối cản vĩnh viễn. Intro 90 frame, phát mưa 900 frame, đợi giọt/vệt cuối tan; native đo tổng 1.167 frame ≈19,45 giây |
| Hố trọng lực (`:gravity_well`) | Sống sót qua ba nhịp hút, giữ tàu ngoài lõi. Intro hai giây, tàu lướt vào vành an toàn trong 45 frame đầu. Trường tâm `(320,260)`, vành 204 px, tâm tàu giới hạn trong bán kính 180 px để không trú ở góc. Hai luồng xoáy cùng chiều từ ngoài vào tâm; bán kính từng viên giảm đơn điệu và bị hấp thụ ở lõi. Giữ các mảnh quái xen trong luồng, dùng art cũ. Ba nhịp bốn giây, thu nốt 2,5 giây, co lõi 1,5 giây; tổng 1.080 frame =18 giây. Chạm lõi mất một điểm khiên qua guard chung và bật ra; đoạn co lõi cuối không gây sát thương |

Cả hai dùng bốn hướng/Shift để né, A thoát. Súng và nuke khóa; icon súng/bom mờ và hướng dẫn đầu lượt phản ánh đúng việc né đạn. Không sinh pickup ngẫu nhiên trong hai event. Nuke tiếp tục khóa trong mọi event theo duyệt trước. Hoàn thành thưởng đúng 50 điểm một lần; chết không thưởng. Đạn mới dùng va chạm thân đạn với hitbox tàu, hỗ trợ focus, dùng chung bảo vệ sát thương 45 frame. Các tọa độ luồng xoáy giữ số thực, lực hút dùng phần dư để không bị lệch do làm tròn và tính từ tâm hitbox tàu.

**Map069 E44 `(12,8)`** thêm máy thử hai event và minigame đầy đủ; X chọn Hủy đúng theo quy ước cancel 1-based của RPG Maker. Lựa chọn thử lưu tạm ở `Game_Temp`, chỉ áp dụng ở Hub. Thử riêng vào intro sau khoảng một giây; thoát khôi phục Variable 19/20 và xóa lựa chọn tạm. Không mở Gamemerr ở Hub. Cả 41 event cũ, mọi trường map khác và 222 ID/tên/thứ tự slot giữ nguyên. Trong Data chỉ đổi Scripts.rvdata2 và Map069.rvdata2; không đổi webapp QA hay asset.

**219 kiểm tra native RGSS đạt**, gồm hồi quy chung, kết thúc/reward/cleanup/chết/retry, khóa súng/nuke/pickup, hitbox thân đạn, bán kính giảm/hướng quay, va lõi/biên trường, các vị trí trú cũ, hủy bằng handler thật của Window_ChoiceList và mở/thoát từ interpreter Hub thật. Bot chỉ gửi phím hướng/Shift, dùng HP/va chạm thật, hoàn thành cả hai với 10/10 điểm khiên; đây là kiểm tra tính khả thi bằng lệnh, chưa thay cho đánh giá độ khó khi chơi tay. Đỉnh fixture: mưa 84 projectile, xoáy 40; canvas dùng lại, projectile mượn bitmap Cache, vệt/loang có giới hạn và thời hạn. Runner: `tools/build_invaders_survival_qa.rb`, `tools/qa_invaders_survival_native.rb`; log/ảnh/scope ở `Save/InvadersSurvivalQA_20261201/`.

## Invaders — lịch sử Game Over, số đếm và nghiên cứu intro, 01/12/2026

Đã hiện toàn bộ `game-over.png` bằng bản copy riêng đủ 640×480, bỏ crop tại dòng 330. Giữ cả phần chữ trong ảnh gốc. Chữ kết quả bổ sung dùng màu tối để đọc được trên vùng sáng. Đã bỏ số đếm chuẩn bị trên HUD và bỏ giá trị thay đổi từng giây khỏi state hiển thị. **Thời gian chuẩn bị bên trong vẫn giữ nguyên** trong lúc chờ duyệt intro thay thế; không sửa file event hoặc pattern ở lượt này.

**154 kiểm tra native RGSS đạt**, gồm kích thước/đoạn dưới ảnh Game Over, ownership ảnh Cache, vùng số đếm đã trống và hồi quy minigame/buff. Chỉ slot 199 thay đổi; giữ thứ tự/ID của 222 slot và toàn bộ map. Log/ảnh/scope: `Save/InvadersIntroDesignQA_20261201/`.

### Thiết kế đang đề xuất, chưa áp dụng

Đã đọc Guide 0 và A1–A4 từ [Sparen's Danmaku Design Studio](https://sparen.github.io/ph3tutorials/danmakudesign.html). A5/A6 và các chủ đề cao hơn tại trang mục lục chưa có bài được liên kết, nên không coi đó là nội dung đã đọc. Các ứng dụng dưới đây là đề xuất cho WCF.

- [A1](https://sparen.github.io/ph3tutorials/ddsga1.html): phối tốc độ và khoảng phát để tạo độ dày có chủ đích.
- [A2](https://sparen.github.io/ph3tutorials/ddsga2.html): phối góc cố định, góc xoay và góc ngắm; chọn hình đạn thể hiện được hướng chuyển động.
- [A3](https://sparen.github.io/ph3tutorials/ddsga3.html): xây từ vòng, quạt và chùm cùng hướng; khác nhau về góc, thời điểm và nguồn tạo ra cách né khác nhau.
- [A4](https://sparen.github.io/ph3tutorials/ddsga4.html): thiết kế khoảng trống và phối nhịp né cả đội hình với né chi tiết; kiểm soát cách các lớp đạn giao nhau.

Intro dự kiến 2–3 giây tùy event: đợt thường rút đi → sprite tạo đội hình bằng chuyển động → cho thấy khoảng nhập cuộc/đường né đầu tiên bằng hiệu ứng không gây sát thương → nguồn tích lực và bắt đầu đánh. Cốc/vòng vây có thể cho tàu lướt vào thay teleport; giới hạn mất điều khiển ở đoạn lướt ngắn. Chỉ dẫn tắt khi đợt thật bắt đầu, không tạo vùng miễn nhiễm cố định. Không dùng số đếm hay hộp hướng dẫn thường trực.

| Event | Hướng intro | Hướng cải thiện pattern |
|---|---|---|
| Pháo hoa | Bốn nguồn bay vào đội hình, con chắn quét ngang phía trước; một vòng đạn mẫu tan trước tàu | Bốn nguồn bắn lệch nhịp với góc mở đầu dịch có kiểm soát, tạo các cánh hoa giao nhau và khoảng trống thay đổi; giữ mục tiêu phá nguồn/con chắn |
| Boss xoắn | Boss vào giữa cùng vệ tinh; hai quạt sáng lên trước lượt quét đầu | Phối hai chiều quay và góc mở, có đoạn ngắt rồi bắn chùm ngắm; các lớp vào lệch thời điểm để còn đường chuyển chỗ |
| Cà phê | Đội quái lắp cốc/bình, tàu lướt vào cốc; giọt đầu rung trước khi rơi | Giữ đội hình bằng sprite và giọt tích tụ; chia lượt rót theo nhóm cột có nhịp, đổi đường rót theo cụm thay random từng giọt độc lập |
| Sóng | Mép sóng và cửa mở tiến từ phải; đường cong mờ gợi hướng luồn đầu | Hành lang lượn liên tục, đổi cao độ theo quãng bay với tốc độ đổi khe có giới hạn; các chỗ thắt cần có khoảng chuyển tiếp |
| Chém | Quái tụ thành vòng vây; vệt chém đầu báo rõ chỗ né | Xếp nhát nối tiếp và đối xứng thành nhịp, khoảng trống dịch chuyển; giữ dấu chuẩn bị đến khi chém, giữ vòng quái và hiệu ứng hiện có |
| Trọng lực | Lõi tụ từ nhỏ, vật thể bắt đầu quay ở xa trước khi bị kéo vào | Hai nhánh xoắn có tổ chức, xen quái và đạn; gom rồi bung thành hình có khoảng thoát. Ngẫu nhiên ở góc/chiều mở đầu mỗi chu kỳ thay vì sinh tự do sát tàu |

Thứ tự đề xuất: duyệt intro và một vòng cải thiện Pháo hoa trước, so trực tiếp với bản gốc; sau đó làm boss rồi từng event còn lại. Giữ asset, đội hình, mục tiêu và cơ chế đặc trưng. Kiểm tra khoảng né theo hitbox thật và tốc độ tàu; giới hạn tài nguyên ở cấp cụm pattern, không xóa đạn lẻ làm hỏng hình đang bay. Chưa thay gameplay ở bước nghiên cứu này.

## Invaders — animation buff của quỷ có cánh, 01/12/2026

Alien2 giữ vai trò hỗ trợ và hệ số tốc độ **1,35**, phạm vi/cách kiểm tra nguồn buff và không cộng dồn giữ nguyên. Đã bỏ lớp đỏ phủ toàn màn hình. Hiệu ứng mới chỉ thể hiện cơ chế đang có:

- Dùng chính `Graphics/Invaders/alien2.png` để dựng bốn pose khép/mở cánh tại runtime. Copy cột pixel nguyên để giữ nét; mặt, thân giữa, sừng trên và kích thước 50×50 giữ nguyên. Các frame thuộc Cache, không sửa file PNG hoặc hitbox. Không mô tả nhân vật là có càng.
- Chu kỳ cast 120 frame: tụ phép 24 frame với các tia sáng hội tụ, chuyển động cánh nhanh khi thả phép rồi về nhịp đập cánh nhẹ. Vòng phép pixel cam vàng lan ra từ nguồn, có viền tối để đọc được trên nền mây sáng. Đây là animation hình ảnh, buff không phải chờ cast mới có tác dụng.
- Địch đang nhận buff có rune tăng tốc ngắn, ánh phép nhỏ quanh thân và hai vệt ảnh theo vị trí di chuyển thật. Vệt ảnh giữ đúng scale cả với mini alien. Hạ nguồn cuối làm ánh buff tan thành hạt; nếu còn nguồn khác thì hiệu ứng nhận buff tiếp tục.
- Dừng và phục hồi bitmap gốc khi chuẩn bị/chạy event hoặc khi người chơi chết. Không animate các sprite alien2 dùng làm thành cốc/giọt cà phê hoặc đạo cụ event. File slot 200 giữ nguyên; không đổi đội hình, AI, nhịp bắn, HP, điểm, nuke hoặc bất kỳ map nào.

Dùng một canvas trong vòng đời scene, không tạo bitmap mỗi frame; tối đa tám xung và 64 hạt. Frame cánh dùng lại qua Cache, canvas được hủy khi retry/thoát. Các trace chỉ lưu ba vị trí gần nhất của từng địch còn tồn tại. Idle không vẽ lại canvas khi không còn hiệu ứng.

**151 kiểm tra native RGSS đạt**, gồm face/body, pose cánh, nhận/mất buff, nhiều nguồn, đạo cụ cà phê, mini, chết/retry và hồi quy chung. Đối chiếu chỉ slot 199 đổi, giữ 222 slot cùng ID/tên/thứ tự; mọi map, file event và PNG gốc không đổi. Log/ảnh đối chiếu ở `Save/InvaderBuffCastQA_20261201/`. Canvas bốn nguồn + 12 địch nhận buff đo khoảng 0,32 ms/lần cập nhật trong fixture 240 lượt; đây là phép đo riêng của hiệu ứng trên máy hiện tại với input/đồng hồ mô phỏng, không phải FPS game hoặc kết quả laptop tester.

## Invaders — khôi phục thiết kế sự kiện, 30/11/2026

Theo yêu cầu tác giả, đã hủy toàn bộ lượt viết lại sự kiện: slot **200 — Random Event Patch** khôi phục **byte-identical** từ snapshot `Save/InvadersEventsQA_20261130/Random Event Patch.rb`, tức bản ngay trước lượt sửa event. Sáu sự kiện cũ giữ nguyên đội hình, sprite, nhịp, chuyển động, hiệu ứng, điều kiện kết thúc và điểm thưởng. Sáu sự kiện mới, director 12 đợt, cấu hình lab và các runner dành riêng cho chúng đã gỡ. Map069 chỉ bỏ E44 do lượt đó thêm; các event khác và thuộc tính map hiện có giữ nguyên.

Thay đổi mới duy nhất về cơ chế là **không cho dùng nuke trong sự kiện**. Guard chung tại `Scene_Invaders#use_nuke` chặn cả `@event_preparing` và `@event_active`, trước mọi trừ bom, âm thanh, flash, sát thương hoặc xóa đạn. Áp dụng cho phím X lẫn lời gọi script; không thêm tác dụng nuke riêng cho từng sự kiện. Khi trở lại đợt thường, nuke hoạt động như trước. Hàng sao bom giữ thiết kế cũ, chỉ giảm opacity khi khóa và tự sáng lại khi mở khóa.

Các cải tiến chung đã duyệt về hitbox/focus, hold fire, bảo vệ sát thương, Zzzz, cleanup, HUD và SE được giữ. Không đổi thứ tự/ID/tên của 222 slot, không đổi map route hay webapp QA. Snapshot, log native và đối chiếu phạm vi ở `Save/InvadersEventRevertQA_20261130/`. Các kiểm tra 12 đợt trước đó chỉ ghi nhận bản đã hủy, không dùng làm kết quả kiểm tra cho bản hiện tại.

**114 kiểm tra native RGSS đạt**: hồi quy phần chung/HUD/SE, túi sáu sự kiện, Gamemerr, guard nuke bằng lời gọi trực tiếp và phím X trong đủ sáu sự kiện, không trừ bom/đổi HP/xóa đạn/phát SE khi khóa, khóa cả giai đoạn chuẩn bị và mở lại ở đợt thường. Có kiểm tra opacity sao bom phục hồi sau event. Đối chiếu xác nhận slot 200 khớp nguyên byte snapshot trước lượt sửa event, 41 event Hub còn lại và các trường map không thay đổi. Input/đồng hồ được mô phỏng; không coi đây là lượt chơi tay.

## Invaders — phần dùng chung, 30/11/2026

### HUD arcade và SE sau khi duyệt thiết kế

HUD hiện dùng **5 trái tim cho 10 điểm khiên**, có nửa tim và silhouette đen cho phần đã mất; khiên phụ là hàng tim xanh chỉ xuất hiện khi có. Bom hiển thị bằng năm ngôi sao sáng/tối, súng dùng icon vật phẩm cùng sáu nấc cấp độ. Điểm là số lớn ở giữa; tiến độ thẻ dùng mặt lưng bài và thanh nhỏ. Kỷ lục nằm ở màn hình kết quả. Hướng dẫn phím chỉ hiện ba giây đầu và khi thua; phần chữ Enter in sẵn trên ảnh Game Over được cắt khỏi vùng hiển thị, không sửa file ảnh.

Trúng đòn có tim rung/mảnh nhỏ rơi; hồi máu làm tim nảy, dùng bom làm sao tan, nâng súng làm icon nảy, nhận thẻ có phản hồi ngắn. Khi ít máu tim đổi độ sáng chậm. Zzzz/đảo hướng dùng icon và vòng thời gian; Zzzz tạm dừng có vòng xám. Các icon tối/xanh được tạo một lần khi mở minigame và dispose cùng HUD, không hủy ảnh Cache.

Bốn SE mới `Audio/SE/WCF_Invader_{Shot,Ball,Beam,Hit}.ogg` là âm tổng hợp ngắn có envelope, dài 60–80 ms. Đạn vẫn ra mỗi 8 frame; SE người chơi giới hạn **24 frame**, địch **30 frame**, hạ địch **15 frame**. Volume bắn 22–24, địch 14, hạ địch 25; beam có âm bật/tắt. Không gọi `Audio.se_stop`, không sửa âm lượng chung hoặc chặn âm bị thương/nhận vật phẩm/nuke. Lệnh âm của các đợt đặc biệt đi qua cùng limiter nhưng pattern, điểm và tác dụng bom giữ nguyên.

Bản này đạt **122 kiểm tra native** (đồng hồ/input mô phỏng, renderer và tài nguyên RGSS thật). Trong 180 frame giữ Z vẫn bắn 23 đợt nhưng chỉ phát 8 SE. Có kiểm tra pixel nửa tim, dispose icon HUD, hướng dẫn/kỷ lục nằm trên ảnh Game Over và sáu baseline sự kiện. Bộ thưởng thẻ **10 case/46 assertion**, NPC **21 case/1.141 assertion** đạt. Bằng chứng mới ở `Save/InvadersHudQA_20261130/`; không phải đo FPS laptop hoặc xác nhận đã nghe thử âm thanh bằng tai. Phần dưới ghi lại bản sửa chung trước khi đổi sang HUD arcade.

Theo yêu cầu tác giả, lượt này sửa phần chung và giữ phần cân bằng/pattern/tác dụng bom riêng của sáu sự kiện để phân tích sau. Chỉ slot **199 — BulletHell** và **200 — Random Event Patch** thay trong pack runtime; giữ nguyên 222 slot/221 dòng CSV, ID, tên, thứ tự và mọi file map. Không đổi Variable 19/20, mốc 1.000 điểm hoặc phần thưởng Gamemerr.

| Vấn đề | Hành vi hiện tại |
|---|---|
| Hitbox thường lệch xuống dưới hình tàu | Hitbox thường và focus dùng cùng tâm tại giữa hình; Shift chỉ giảm kích thước còn bán kính 4 pixel và giảm tốc độ. Sửa giới hạn trên/dưới theo sprite có gốc ở chân để cả hình nằm trong màn hình |
| Nhiều nguồn sát thương lấy hết khiên trong một frame | Mỗi lần bị thương có **45 frame = 0,75 giây** bảo vệ, tàu nhấp nháy nhẹ. Mọi nguồn đi qua cùng `damage_player`; vẫn nhận được vật phẩm khi được bảo vệ. Sát thương vượt khiên phụ được trừ tiếp vào khiên chính |
| Phải nhấn Z liên tục; đầy đạn có thể nuốt input bom/thoát | Giữ Z bắn mỗi **8 frame** với giới hạn đạn cũ. Beam xuyên cấp 6 vẫn bật/tắt theo từng lần nhấn; trúng đòn tắt beam và giữ Z không tự bật lại. X dùng bom, Shift focus, A thoát, Z chơi lại khi thua |
| Zzzz chỉ trì hoãn một lần sinh địch | **600 frame = 10 giây của đợt thường**, nhân đôi khoảng sinh địch và cooldown phát bắn kế tiếp; hiện đếm ngược. Tạm dừng trong chuẩn bị/đợt đặc biệt, không sửa thời gian đòn tấn công riêng của sự kiện. Hết thời gian trở về nhịp thường |
| HUD thiếu thông tin; vẽ lại quá nhiều | Hiện khiên, điểm/kỷ lục, loại/cấp súng, bom, tiến độ thẻ, hiệu ứng và phím điều khiển. Cửa sổ so sánh state và chỉ vẽ lại khi dữ liệu đổi; nhiều thay đổi trong một frame được gộp. Bỏ sprite/bitmap riêng chỉ để vẽ số bom |
| Powerup rơi ngoài màn hình; cleanup retry thiếu | Hủy powerup hết màn hình, compact danh sách; không xét đạn bắn vào powerup khi `DESTROY_PUPS=false`. Dọn mọi sprite/bitmap do scene sở hữu, giữ bitmap mượn từ Cache, xóa tham chiếu game-over cũ; cleanup chịu được gọi lặp |
| Chọn đợt đặc biệt lặp ngay | Dùng túi xáo trộn; với sáu trọng số mặc định bằng nhau, mỗi túi chứa đủ sáu sự kiện, tránh lặp ở ranh giới túi. Giữ chế độ FORCE_EVENT_ID; không chuẩn bị một sự kiện rỗng nếu mọi trọng số bằng 0 |

State mới chỉ thuộc scene minigame, không ghi thêm dữ liệu vào save. Không cần Game mới cho các sửa đổi này. Không sửa nội dung web app QA hoặc vị trí/thiết lập event trong Test Hub.

**120 kiểm tra native RGSS301/Ruby 1.9.2 đạt**: hình học hitbox/dấu focus, đạn chồng/sát thương nhiều nguồn/biên 45 frame, pickup trong lúc bảo vệ, hold fire/beam/đầy đạn, Zzzz và pause/expire, cập nhật scene trọn 180 frame, retry thực qua Z và chín lần retry, ownership Cache, HUD đo bằng font thật cùng ảnh renderer, túi 120 lượt/forced mode/pool rỗng, Gamemerr và sáu baseline nuke/đội hình/điểm trước sửa. Đồng hồ và input được mô phỏng bằng lệnh; không coi đây là kiểm tra FPS laptop hoặc lượt chơi tay toàn bộ minigame. Bộ thưởng thẻ vẫn đạt **10 case/46 assertion**, phản hồi NPC **21 case/1.141 assertion**.

Runner: `ruby tools/build_invaders_core_qa.rb Save/<folder-moi>` cùng `tools/qa_invaders_core_native.rb`. Bằng chứng/snapshot trước sửa: `Save/InvadersCoreQA_20261130/` (`native-result.json`, `scope-result.json`, ảnh/log). Runner và junction tài nguyên được dọn sau kiểm tra; giữ ảnh/log để review.

Phần để sau: tác dụng nuke trong cà phê/sóng/chém, telegraph/hitbox riêng của từng sự kiện, nhịp boss, điểm thưởng và tối ưu số sprite/đạn riêng. Bảo vệ sát thương dùng chung có hiệu lực với đòn chém nhưng không thay code hoặc pattern của đòn đó.

## Lỗi đã xác nhận và đã sửa

| Vị trí | Lỗi và điều kiện tái hiện | Sửa đổi |
|---|---|---|
| Galv Layer Graphics: `Layer_Graphic#dispose` | Plane hủy bitmap từ `Cache.layers`; nhiều layer dùng cùng file có thể cùng giữ bitmap đó | Plane bỏ tham chiếu và tự dispose, giữ bitmap cho cache/đối tượng khác; dispose lặp trở thành no-op |
| Galv Layer Graphics: `yoffset` | Offset dọc thay theo `display_x`; camera đi ngang có thể kéo lệch layer dọc | Dùng `display_y` |
| Galv Layer Graphics: `init_settings` | Đọc vị trí scroll đã lưu từ layer 0 của map hiện tại, trong khi `dispose` ghi vào scratch `$game_map.layers[0]` | Đọc đúng scratch để refresh không reset/đọc nhầm offset |
| Dekita Particles: `Particle_Core#dispose` | Hủy bitmap lấy từ `Cache.particle`, gây ảnh hưởng tới particle/weather khác dùng cùng ảnh | Chỉ dispose sprite, giữ bitmap cache và cho phép cleanup lặp an toàn |
| MOG Anti Animation Lag: queue cleanup | Queue có thể chứa bitmap trùng/đã hủy hoặc bitmap đã được animation mới mượn lại | Khử trùng, bỏ entry nil/đã dispose, kiểm tra reference count và giữ entry đang được dùng cho lần dọn sau |
| MOG Anti Animation Lag: `SceneManager.dispose_animation_garbage` | Scene cleanup trước New Game chưa có `$game_temp` có thể gọi method trên nil | Guard `$game_temp` trước khi đọc queue |
| Exporter KK20 | Runtime mode 0 nhưng file export mode 1; một lần import toàn bộ có thể tái bật export/thoát game | Export cũng đặt mode 0, không thay runtime importer vốn đã đúng |
| `rvdata2_audit.rb`: compare/diff script | Dùng vị trí CSV để chọn filename; CSV thiếu slot khiến report ghép sai script và báo thiếu giả | Chọn filename theo tên slot runtime; CSV được khớp lại riêng, không sort Script Editor |

Trong lượt 30/10, chỉ ba slot code runtime bị thay source: 138 `Galv's Layer Graphics`, 141 `anti-animation lag`, 189 `Particles`. Số slot, thứ tự, ID và tên giữ nguyên. Backup trước sửa tại `Data/codex_backup_scripts_review_20261030/Scripts.rvdata2`. Mọi thay đổi runtime có sẵn trước lượt review vẫn được giữ. Lượt 15/11 sửa thêm năm slot dùng chung, xem [báo cáo hiệu năng](performance-audit-2026-11-15.md).

## Chuỗi method đã đối chiếu

| Method | Thứ tự định nghĩa quan trọng | Kết luận |
|---|---|---|
| `Game_Player#update_scroll` | Stock → Lune 135 → Enhanced Camera 204 | Enhanced dùng nhánh riêng hoặc gọi alias Lune theo strength. Không loại Lune khi chưa kiểm tra cả fallback |
| `Game_Map#setup` | Stock → Galv Layers → Anti Animation Lag → Victor Fog → Galv Char → Yanfly Restrict → KUL Core → Terrain → Particles | Cleanup/setup lồng nhau; patch animation queue đã sửa. Transfer vẫn cần kiểm tra trong Game.exe |
| `Spriteset_Map#update_pictures` | Stock → Pictures under Characters 124 → Picture Bug 147 | Body Woratana bị bản load sau thay. Phần `Sprite_Picture#update` vẫn đổi viewport cho ID 30–35 |
| `Sprite_Picture#update` | Stock → Woratana 124 → Fixed Pictures 148 → Flip Pictures 174 | Fixed Pictures ghi Z và có thể chọn viewport sau Woratana. Cần chốt quyền ưu tiên nếu cùng dùng ID 30–35 và Z explicit; chưa đổi chính sách hiển thị |
| `Sprite_Base#dispose_animation` | Stock → Victor Animation 136 → MOG Anti Lag 141 | Phần cleanup tùy anti_lag_animation; đã thêm bảo vệ bitmap còn reference. Cần playtest animation đồng thời và transfer giữa animation |
| `Window_Message#update_placement` | Stock → Pop Message 203 | Phải giữ reset giữa bubble và khung thường, đo tiếng Việt và cleanup face/BubbleTag |
| `Scene_SimplePhoneChat#apply_choice` | Cutscene Group Chat 197 → Custom Menu 198 | Bản cuối đang gọi `commit_choice_side_effects`, giữ switch/variable/result cùng lịch sử chat; không phát hiện lại lỗi mất nhánh ở code hiện tại |
| `Scene_Map#update` | Stock → Event Popup → Text Over Event → Transform → Shrimp → Atlantis manager | Có nhiều hook cùng frame; ưu tiên kiểm tra manager rebind theo map_id và không cập nhật gameplay trong scene phụ |
| `Scene_Base#terminate` | Stock → Weather → Anti Lag → Particles → Title Logo | Particle không còn phá bitmap cache; queue animation không được hủy tài nguyên đang được dùng |

Nguồn chuỗi là AST của runtime (`ruby -W0 tools/script_inventory.rb overrides`). AST không giải thích đầy đủ `define_method`, `class_eval`, code eval động, alias gián tiếp hoặc điều kiện chạy; các kết luận trên còn dựa vào đọc body method.

## Những điểm giữ lại để playtest hoặc quyết định riêng

- **Viewport picture**: xác nhận ưu tiên picture ID 30–35 so với Variable 6/Fixed Pictures trước khi hợp nhất adapter. Chưa thay code vì cả hai có thể đang được scene dùng có chủ ý.
- **KUL và Map Effects**: KUL vẽ trên viewport map, Map Effects có viewport tổng hợp. Các shot có zoom/blur/tone cần test cả đèn, bubble và frame reveal. Không gỡ Map Effects vì nhiều cutscene đã dùng.
- **Fog chồng lớp**: Victor Fog, KUL Fog, Galv Layers và weather có thể đồng thời tạo lớp phủ; chỉ phát hiện lỗi thị giác khi một map thật bật nhiều hệ. Không tắt toàn bộ fog chỉ vì cùng chức năng.
- **Bộ nhớ cache**: bitmap layer/particle nay sống theo cache thay vì bị từng sprite hủy. Cần đo bộ nhớ khi chơi dài qua nhiều layer lớn; nếu cần giới hạn cache, phải dùng cơ chế theo dõi người mượn thay vì dispose cả cache khi vẫn còn đối tượng hiển thị.
- **Switch/Region**: vùng 3/4/19/98 và Variable 4/20 cần đối chiếu event sử dụng hiện tại trước khi gọi là xung đột đang xảy ra. Các ghi chú lịch sử chưa đủ để tự di chuyển ID.
- **Dekita dependency**: header nhắc D13x Core 2.5+ nhưng runtime không có slot riêng tên đó. Bản Particles hiện chứa code cốt lõi đang dùng; chưa có bằng chứng một constant thiếu gây crash nên không tự cài thêm một core lạ.
- **Âm thanh**: Yanfly System Options bọc `RPG::BGM/BGS/ME/SE#play`; không tìm thấy lý do để đổi RTP SE sang file tự tạo trong lượt này. Crash native phải tái hiện trong Game.exe, không kết luận từ phần mở rộng file.
- **Script đã tắt**: Theo Anti Lag, Galv Cam Slide/Region Effects, KUL menu addon và Disable key không tham gia code runtime. Không “sửa conflict” bằng cách xóa chúng hoặc bật trở lại.

## Bằng chứng kiểm tra

`tools/test_script_graphics_lifecycle.rb` lấy body class thật, dùng stand-in cho Bitmap/Sprite để kiểm tra ownership và offset. Cùng bảy case chạy trên source backup cũ cho 2 failure và 5 error; chạy trên source đã sửa cho **7 case, 18 assertion, 0 failure/error**.

Các case bao gồm layer dùng chung bitmap, particle dùng chung bitmap, offset Y khi camera X/Y khác nhau, refresh giữ offset, queue trước New Game, bitmap animation đang được mượn lại và queue chứa entry đã dispose.

```text
ruby tools/test_script_graphics_lifecycle.rb
ruby -W0 tools/script_inventory.rb check
ruby -W0 tools/script_inventory.rb check-patch-scope
```

`check` kiểm tra parse, export và CSV; `check-patch-scope` hiện đối chiếu backup 30/10 để bảo đảm đúng tám slot source đổi sau cả hai lượt và toàn bộ identity/order giữ nguyên. `check-performance-scope` đối chiếu riêng backup 15/11, chỉ cho phép năm slot của lượt tối ưu. Khác CRLF/LF hoặc thụt lề trong comment không tính là khác logic; semantic audit hiện bằng 0.

Các audit route hiện có cũng chạy qua: cú pháp script trong các map đã review `errors=0`; KUL handoff 49 black transfer/148 entry page `failures=0`; mê cung, sáu page preparation và Test Hub đều `errors=0`.

Đây là kiểm tra offline, chưa phải chạy đồ họa/native trong VX Ace. Playtest còn cần: mở Title trước New Game; refresh layer đang hiện cùng ảnh; chuyển map/menu khi animation chạy; chuỗi KUL/CG; Pop Message → thoại thường → Group Chat; và mở lại save cũ. Native KGL/audio và bố cục camera không thể được chứng minh bằng các stand-in này.
