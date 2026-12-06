# Map069 — Route Checkpoint Hub

Map069 là map playtest-only `44×32` với 42 event. Không có production transfer dẫn tới đây. Tester vào hub từ New Game/Test Play để rút ngắn thời gian chạy lại route.

## Quy tắc bảo toàn dữ liệu

- Vị trí, graphic, walk animation và step animation của event do người dùng chỉnh trong RPG Maker là dữ liệu có thẩm quyền. Không dựng lại toàn bộ Map069 hoặc bật/tắt animation hàng loạt.
- Khi chỉ sửa choice/page, giữ nguyên tọa độ và các thuộc tính graphic hiện có.
- Mọi nhóm lựa chọn nhánh phải có `Hủy`; hủy không thay switch, variable, điện thoại hoặc teleport.
- Không dùng F8 hoặc phím tắt quay lại hub. Tester có thể về Title và chọn chơi mới.

## Trạng thái checkpoint phải khôi phục

Mỗi checkpoint chịu trách nhiệm cho toàn bộ state cần thiết, không chỉ destination map:

- switch/variable route;
- Self Switch của các map route;
- sprite player, transparency, through, speed và frequency;
- KUL, player/event light, Map Effects, layer và screen fade;
- timeline ngày/giờ của điện thoại;
- Contacts, Group Chat, lựa chọn đã ghi và tin nhắn đã có tới checkpoint;
- đúng page autorun/free roam của map đích.

Trước khi áp checkpoint, runtime reset Switch 30–81 cùng các switch dùng chung của route, Variable 30–58 và 80–84, Self Switch của các map route, light/effects/layers và dữ liệu chat tạm. Sau khi seed điện thoại, state route được áp lại lần cuối để preset chat không ghi đè lựa chọn nhánh.

## Nhóm checkpoint hiện có

- Mở đầu: Silverwing, thành phố, bus, Wanderer Office.
- Atlantis nhà/kho: nhà Hải Quỳ, tiệm sách, kho tối, kho sáng, ký ức, mê cung, vòng vây, chase và hậu chase.
- Siêu thị: vào siêu thị, chuẩn bị quà và tiệc; choice chọn món/người nhận phải hỗ trợ đủ ma trận.
- Mì cay: tiệm mì, chuẩn bị, bếp và tiệc; choice giữ hai nhánh Aira/Hải Quỳ.
- Sách: preparation/party/ending cho Shylvie và Hakase.
- Chủ tiệm/Vực Sâu: checkpoint bắt đầu route owner-first.
- Hỏi Leo: bus, ba cửa hàng, preparation và party; choice giữ đủ ba nhánh.
- Hỏi Shylvie: tiệm đá, preparation, party và ending; choice giữ đủ bốn loại đá/người nhận.
- Các event bữa tiệc/hậu truyện phải cho chọn biến thể trước khi teleport, không mặc định một trường hợp.
- Một event riêng cho phép nghe thử danh sách BGM đã duyệt và dừng nhạc.
- **E043 — Thử biến hình**, tại `(6,7)`, sprite `!$HaiQuyRiu`. Riu có sẵn. Menu gồm **Thử biến hình**, **Mở từng thẻ** (Gamemerr/Sanic/Diana), **Thiết lập nhanh** (mở cả bốn hoặc chỉ giữ Riu), **Hủy**. Thử dùng đúng các thẻ đã mở, không tự mở tất cả. Reset chỉ khóa ba phép trong lượt hiện tại và khôi phục dạng gốc, giữ bộ sưu tập/quest/điện thoại. X trong màn hình chọn form trả về dạng gốc qua 127. Mọi menu tối đa bốn lựa chọn, có Hủy bằng X. Vị trí, sprite và thiết lập event được giữ; 40 event khác không thay đổi.

## E044 — thử Invaders

Máy game tại **`(12,8)`**, sprite `!$gamemachine02`, same as player/action button. Chỉ thêm event này; cả 41 event cũ và các trường map khác giữ nguyên từng thuộc tính, gồm vị trí, graphic, walk/step và page.

Selector có đủ **Pháo hoa**, **Locktopus**, **Mưa cà phê**, **Sóng**, **Vòng vây chém**, **Hố trọng lực**, **Anemate**, **Dơi con**, **Beanie**, **Vierie**, **Vierie (Beam 6)**, **Minigame đầy đủ**, **Quay lại**. Dùng ↑/↓ chọn, Z bắt đầu, X quay về Hub không thay state. Thử riêng vào event sớm, rồi chỉ chọn loại đó cho các lần đặc biệt tiếp theo; bản đầy đủ giữ nhịp thường và đủ mười event. Chỉ danh sách selector thay đổi; vị trí và các thiết lập event do người dùng chỉnh được giữ nguyên.

Nếu tàu đang đứng đúng vùng xuất hiện boss hoặc đội hình Pháo hoa, tàu được đẩy xuống ngoài sprite lúc event bắt đầu; nếu an toàn thì không đổi vị trí. Bay vào boss sau đó làm tàu chịu sát thương, boss vẫn sống cho tới khi bị bắn hết HP.

Ở **Locktopus**, boss có 500 HP và luôn nhận sát thương. Thanh máu, tên và số HP ở sát đáy màn hình. Khoảng 8 giây đầu đạn thưa hơn để bắn; 9 giây sau đạn dày hơn, người chơi có thể né hoặc mạo hiểm tiếp tục bám bắn. Không có khiên. Boss phát hết chiêu hẹn giờ và chờ đạn ra khỏi màn hình trước khi chuyển pha; không xóa đạn đột ngột. Quạt hai cánh, vòng khuyết hai tốc độ, rèm chéo và xoắn kép từ bóng mờ đều xuất hiện trong chu kỳ đầu; qua mốc 300 và 100 HP chúng có thêm viên và bay nhanh hơn. Bản này đang chờ tester chơi thử.

Ở **Anemate**, alien0 bản gốc lớn hơn, có **500 HP**; thanh máu, tên và HP ở sát đáy màn hình. Phân thân nhỏ và mờ hơn. Qua bốn mức HP của boss, mỗi đợt tạo ngẫu nhiên **2–3 / 3–4 / 4–5 / 5–6** phân thân, mỗi con có lần lượt **3 / 4 / 5 / 6 HP**. Các mốc chuyển pha là **375, 250, 125 HP**: boss lóe sáng, vỡ mảng sprite và phát tia sáng; mảng cuối vỡ ở 50 HP. Phân thân bay tới các điểm neo thay đổi theo đợt rồi orbit quanh đó; HP thấp tăng tốc bay, lao và đạn. Boss luôn nhận sát thương. Trong khoảng chuẩn bị, người chơi chọn bắn boss hoặc diệt phân thân. Bốn chiêu lần lượt là quạt giao nhau, rèm khóa lối, phân thân lao theo vị trí đã khóa, và hợp thể tạo thêm vòng đạn. Diệt phân thân trước khi chúng bắn hoặc nhập vào boss sẽ giảm phần đạn tương ứng. Khi chiêu kết thúc, các phân thân còn lại bay về boss và mờ đi; đạn bay hết màn hình rồi mới tạo đợt mới. Hạ boss làm đạn còn lại mờ dần, không gây sát thương sau chiến thắng. Test Hub chỉ thêm lựa chọn trong menu E044, không đổi vị trí hay thuộc tính event trên map.

- Mưa: sống sót tới khi mưa tạnh. Không có intro riêng: đợt quỷ đỏ đầu tiên xuất hiện sát mép trên ngay khi event bắt đầu. Các rèm đạn lệch nhịp có hai khe tại vùng tàu, xen quạt chẵn ngắm vị trí hiện tại. Khe/nguồn/gió đổi theo chu kỳ và tốc độ tăng vừa phải; giữ Shift để lách qua. Dùng nguyên sprite quỷ đỏ, không có cốc.
- Hố: lõi hiện và pha hút bắt đầu ngay, không có intro riêng. Vật thể sinh ngoài đủ bốn mép, xoay một vòng vào tâm và nằm lại; đạn kích thước gốc, đủ bốn màu quái kích thước 0,72. Gần mắt bão an toàn hơn trong pha hút. Khi lõi lóe sáng, tản ra để né chính các vật thể bị hất từ tâm. Lực hút yếu và tắt ngay khi hất. Tàu di chuyển toàn màn hình, không có giới hạn tròn hay va lõi; dấu hitbox Shift vẽ trên lõi.
- Hai event khóa súng/nuke và làm mờ icon. **A** thoát về Hub; **Z** chơi lại khi thua. Muốn đổi loại thử thì A thoát, tương tác máy lần nữa.

Lựa chọn chỉ thuộc Game_Temp và chỉ áp dụng khi ở Map069. Thoát khôi phục điểm/kỷ lục Variable 19/20 và xóa lựa chọn tạm; không ghi cấu hình vào save, không thay checkpoint/điện thoại. Máy thật ở Map019 giữ phần thưởng Gamemerr 1.000 điểm; Hub không mở thẻ.

## Kiểm tra sau khi thêm checkpoint

1. Bắt đầu New Game vào Map069.
2. Chọn từng nhánh rồi Hủy: player phải ở nguyên hub, state không đổi.
3. Chọn từng checkpoint: map đích không được đen vĩnh viễn, player có đúng sprite và có thể di chuyển khi tới free roam.
4. Mở điện thoại: timeline, Contacts và tin nhắn phải tương ứng checkpoint.
5. Thử vào/ra phòng phụ rồi quay lại map chính để phát hiện duplicate NPC hoặc state staging sai.
6. Không dùng công cụ dựng lại map sau khi người dùng đã di chuyển/clone event trong editor.

Ở **Dơi con**, alien1 có 500 HP và thanh máu ở cuối màn hình. Boss xen kẽ phase debuff và phase tấn công; mỗi phase chọn ngẫu nhiên một chiêu khác chiêu gần nhất cùng nhóm. Debuff: ném lon powerup_bad nhắm người chơi, bay ngang rải lon, hoặc gọi 3–4 lon trên cao để người chơi bắn phá trước khi boss bay tới lon gần nhất và hồi 28 HP. Lon chạm người chơi đảo hướng trong 120 frame. Tấn công: 5–8 nhát chém thẳng liên tiếp có cảnh báo, lao cắn hồi 18 HP khi gây sát thương, bắn lưỡi chém cong từ hàng 2 của Crescent.png, hoặc tạo vòng an toàn nhỏ và chém liên tục vùng bên ngoài sau thời gian báo trước. HP thấp tăng nhịp và số chiêu, sprite boss vỡ dần; va chạm không giết boss. Có thể chọn Dơi con ở Test Hub E044; không đổi vị trí event trên map.

Ở **Beanie**, alien2 là boss solo 500 HP, có thanh máu ở cuối màn hình và nhận sát thương liên tục. Bốn chiêu chọn ngẫu nhiên, không lặp ngay chiêu gần nhất: Espresso bắn các chùm Beanie bé ngắm vị trí người chơi; Latte art bắn vòng đạn có khe; Hơi nóng báo trước các cột nguy hiểm rồi dâng lên; Tràn ly để boss bay ngang và rải các Beanie bé bay cong. HP dưới 300 và 150 tăng số chùm, nhịp và phối hợp đạn. Đạn dùng lại Graphics/Invaders/alien2.png ở tỉ lệ 0,42 như event Mưa; không tạo hạt cà phê mới. Sau mỗi chiêu, đạn bay hết rồi boss nghỉ một lúc trước khi ra chiêu tiếp. Thắng khi hạ boss; không có đồng đội hay buff. Chọn Beanie ở Test Hub E044; không đổi vị trí event map.

Ở **Vierie**, alien4 có 500 HP, thanh máu cuối màn hình và bốn pha chọn ngẫu nhiên, không lặp ngay pha trước. **Ricochet:** tường khiên bao quanh màn hình, loạt `elazor_reflect` nảy liên tục ở bốn mép và nhanh dần sau mỗi lần nảy; hết pha tường mờ đi và đạn tiếp tục bay ra ngoài. **Phản đòn:** sprite alien4S báo đang dựng khiên, còn khe khiên bị giấu; hình khiên chỉ lóe khi chạm đạn. Đạn thường qua khe gây sát thương, đạn chạm khiên bị phản lại. Beam cấp 6 luôn bị khiên chặn và liên tục tạo đạn phản theo nhịp, không làm quá tải khiên. **Shield bash:** báo trước một trong ba làn, boss cầm khiên lao từ trên xuống, rồi xuất hiện trên làn khác; lặp lại 3–6 lần tùy HP. **Hấp thụ:** boss bỏ khiên và đứng im khoảng ba giây, thanh HP đổi xanh; mỗi đòn trúng gây bốn lần sát thương thường và làm boss lớn hơn trong phần còn lại của trận (giới hạn kích thước). Khi đạt kích thước tối đa, Vierie không chọn lại pha Hấp thụ. Sau chiêu, boss chờ đạn bay hết trước khi ra chiêu tiếp. Test Hub có lựa chọn **Vierie (Beam 6)** cấp sẵn súng xuyên cấp 6; dùng Z bật beam như trong minigame. Lựa chọn **Vierie** giữ trang bị mặc định để so sánh. Không đổi vị trí hay thuộc tính event map.
