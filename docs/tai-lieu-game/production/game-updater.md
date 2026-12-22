# Bộ cập nhật game trên Windows

Trạng thái ngày 22/12/2026: đã công bố [bản tester **0.1.0-test.16**](https://github.com/Vuongtiger98/WCF/releases/tag/v0.1.0-test.16) từ commit `8ac52e75905563b37503a841a1d54149f06e9575`. Bản này sửa route mì cay, cảnh Hải Quỳ bị tuyết vùi và đường chạy của các nhân vật; [ghi chú phát hành](releases/0.1.0-test.16.md). Manifest có `requiresNewGame=false`, 31 asset Release khớp dung lượng và SHA-256 với build sạch. Updater trên bản đóng gói test.15 nhận ra test.16 và báo 6 file cần cập nhật khi chạy `-CheckOnly`, không thay file game.

Trạng thái ngày 22/12/2026: đã công bố [bản tester **0.1.0-test.15**](https://github.com/Vuongtiger98/WCF/releases/tag/v0.1.0-test.15) từ commit `11694b3df77f32dd4486b6e87e7f8a0f210383da`. Bản này thêm sprite và diễn xuất văn phòng Giáng sinh, giảm tốc độ di chuyển; [checklist HTML](https://github.com/Vuongtiger98/WCF/releases/download/v0.1.0-test.15/wcf-test15-checklist.html) bao quát từ các sửa sai lệch kịch bản tới hiện tại. Manifest có `requiresNewGame=false`; 32 asset Release khớp tên, dung lượng và SHA-256 với build sạch; [ghi chú phát hành](releases/0.1.0-test.15.md).

Trạng thái ngày 21/12/2026: đã công bố [bản vá tester **0.1.0-test.14**](https://github.com/Vuongtiger98/WCF/releases/tag/v0.1.0-test.14) từ commit `622ee85f3a46a09430b798041470a8bcfd5ff147`. Bản này sửa dữ liệu map gây `dump format error` khi vào cảnh quà từ Test Hub. Bản test.13 đã chuyển về nháp để updater không phát tiếp; updater trong bản thử test.13 đã nhận diện test.14 và báo chín file cần cập nhật. Cả 31 asset Release đã khớp SHA-256 với build cục bộ; [ghi chú phát hành](releases/0.1.0-test.14.md).

Trạng thái ngày 21/12/2026: đã công bố [bản tester **0.1.0-test.13**](https://github.com/Vuongtiger98/WCF/releases/tag/v0.1.0-test.13) từ commit `09e6e754df948942091da82e25fef84834c624c0`. Bản này đồng bộ thoại các route quà, chat điện thoại và tương tác tiệm đá. Cả 31 asset Release đã khớp SHA-256 với build cục bộ; [ghi chú phát hành](releases/0.1.0-test.13.md).

Trạng thái ngày 15/12/2026: đã công bố [bản tester **0.1.0-test.12**](https://github.com/Vuongtiger98/WCF/releases/tag/v0.1.0-test.12) từ commit `cc7465d126ac56dd6b5ac492cb6ceb6bf9503c3b`. Bản này sửa route mì cay và tăng thời gian chờ kiểm tra bản mới khi mở game. Có 31 asset Release đã khớp SHA-256 với build cục bộ; [ghi chú phát hành](releases/0.1.0-test.12.md). Người dùng bản cũ bỏ lỡ thông báo tự động cần chạy `GameUpdate.bat` một lần để nhận phần sửa.

Trạng thái ngày 14/12/2026: đã công bố [bản tester **0.1.0-test.11**](https://github.com/Vuongtiger98/WCF/releases/tag/v0.1.0-test.11) từ commit `d596e001c7a92a20be8f5278d1b11dc74bf31540`. Bản này thêm cutscene Sierra và animation chỉnh mã, chuyển quán mì sang parallax, cập nhật sprite ngủ và bản thử cơ chế nhìn lại trong mê cung. Có 31 asset Release đã khớp SHA-256 với build cục bộ; [ghi chú phát hành](releases/0.1.0-test.11.md).

Trạng thái ngày 08/12/2026: đã công bố [bản tester **0.1.0-test.10**](https://github.com/Vuongtiger98/WCF/releases/tag/v0.1.0-test.10), từ commit `3b960ef77559d769da802735d8943cc3e2811dc8`. Bản này đưa web app QA V4 vào gói game và cập nhật tự động, cùng các sửa thoại, camera/pop, route và cảnh ăn mì/câu tôm. Updater test.9 đã được kiểm tra nhận bản mới qua API công khai; nâng cấp test.9 → test.10 trên bản sao giữ save, Gallery và ảnh bằng chứng.

Trạng thái ngày 06/12/2026: đã công bố [bản tester **0.1.0-test.9**](https://github.com/Vuongtiger98/WCF/releases/tag/v0.1.0-test.9), gắn với commit `80fcdb1fea3a73b9c129197a3bd7beb4f1a0ca0a`, cập nhật minigame Invaders và các trận boss; [ghi chú phát hành](releases/0.1.0-test.9.md). Không cần Game mới; updater giữ save, bộ sưu tập và thiết lập. Các bản trước: [test.8](releases/0.1.0-test.8.md) bổ sung phản hồi NPC khi biến hình; [test.7](releases/0.1.0-test.7.md) thêm bốn dạng biến hình; [test.6](releases/0.1.0-test.6.md) đồng bộ ending hint; [test.5](releases/0.1.0-test.5.md) sửa cuộn web app; [test.4](releases/0.1.0-test.4.md) thêm giao diện kiểm tra cập nhật. Thư mục `dist/` chứa kết quả đóng gói và được Git bỏ qua.

## Cách hoạt động

Người chơi đóng game rồi chạy `GameUpdate.bat` trong bản game đã giải nén. Máy cần Windows PowerShell 5.1 trở lên, kết nối HTTPS và quyền ghi vào thư mục game; không cần Git, GitHub CLI hoặc tài khoản GitHub.

Bộ cập nhật đọc Release đã công bố của `Vuongtiger98/WCF`, tìm file `wcf-update.json` và chọn phiên bản SemVer cao nhất trong 100 Release gần nhất. Nó không tải trực tiếp nhánh `master`, commit hoặc tag chưa có Release. Khi chưa có bản phù hợp, chương trình báo chưa có cập nhật và giữ nguyên game.

`gameupdate/config.json` đặt kênh:

- `tester` (mặc định): nhận Release chính thức và prerelease đã công bố.
- `stable`: chỉ nhận Release chính thức, bỏ qua prerelease.

Draft luôn bị bỏ qua. Phiên bản thấp hơn bản đã cài không được tự động cài đè. Cùng một phiên bản có thể sửa lại file bị thiếu hoặc hỏng.

Từ `0.1.0-test.3`, `Game.exe` có màn hình kiểm tra phiên bản trước Title và tự chuyển sang cửa sổ cập nhật khi có bản mới; hoàn tất thì tự mở lại game. Không có bản mới/mất mạng thì vào game. Tải/cài vẫn chạy ngoài RGSS, giữ nguyên cơ chế backup/rollback. [Thiết kế và bằng chứng startup](../scripts/startup-update-2026-11-17.md).

## Phạm vi file và dữ liệu người chơi

Các file chính thức được quản lý gồm `Game.exe`, `Game.ini`, `Game.rvproj2`, DLL Khas, `Data/*.rvdata2`, tài nguyên ảnh/âm thanh/video, thư viện `System`, bản thân bộ cập nhật và từ `0.1.0-test.10` là payload web app V4. Gói tải chia theo Data, System, từng nhóm Graphics/Audio, QA và phần runtime. Chỉ nhóm có file khác bản cài đặt mới cần tải; sau khi xác minh, chỉ file khác hoặc thiếu được thay. Payload `Data/WCF_QA_V4.rvdata2` nằm trong `wcf-qa.zip` để updater của test.9 vẫn chấp nhận manifest. Bản game đầy đủ có sẵn `WonderChristmas_QA_Offline_V4/`; bản cập nhật từ test.9 sẽ giải nén V4 khi game mở lại sau cập nhật, kể cả khi mất mạng.

Manifest mô tả toàn bộ phiên bản đích. Vì vậy có thể cập nhật qua nhiều phiên bản, không cần lần lượt cài từng bản vá. File chính thức bị bỏ ở phiên bản mới chỉ được xóa nếu manifest đã cài trước đó xác nhận nó thuộc game. File lạ không tự động bị xóa. Mod trùng đường dẫn với file chính thức có thể được thay bằng bản chính thức.

Các dữ liệu sau không nằm trong gói cập nhật:

| Dữ liệu | Xử lý |
|---|---|
| `Save*.rvdata2` ở thư mục gốc | Giữ nguyên |
| Toàn bộ `Save/`, gồm gallery và thiết lập điện thoại | Giữ nguyên |
| `Graphics Settings.cfg` | Giữ thiết lập KUL của máy |
| `HaiQuy.txt` | Giữ cả trạng thái có hoặc không có file của Easter egg |
| `gameupdate/config.json` | Chỉ được cấp trong bản game đầy đủ; cập nhật giữ cấu hình hiện tại |
| Web app QA V4: `index.html`, `README.txt`, `app/*`, `data/*.js`, `faces/*.png` | Có sẵn trong bản đầy đủ; updater cài từ payload đã xác minh |
| Dữ liệu test trên trình duyệt và `WonderChristmas_QA_Offline_V4/evidence/` | Giữ nguyên; updater không quản lý ảnh/video/save do tester thêm |
| Tài liệu khác, script Ruby xuất rời, công cụ tạo web app, file nguồn ảnh, backup Data, `.git` | Không đóng gói |

Giữ save không có nghĩa mọi save đều tương thích. Tác giả có thể đánh dấu `requiresNewGame`; updater sẽ hiện yêu cầu chơi mới nhưng vẫn giữ save cũ. Cờ này chỉ thông báo, không tự đổi hoặc xóa dữ liệu save.

Từ `0.1.0-test.2`, theo yêu cầu tác giả, updater không chặn thư mục dự án, `.git`, `Game.rvproj2` hoặc danh mục xuất script. Bản tester có `Game.rvproj2` để mở trong RPG Maker UI. Đóng game và RPG Maker trước khi cập nhật. Chỉ hỗ trợ bản game giải nén, không trộn với `Game.rgss3a`.

Người đang dùng updater `0.1.0-test.1` cần giải nén gói bootstrap mới một lần trước khi cập nhật: bản cũ còn chốt chặn và chưa cho phép đường dẫn `Game.rvproj2` trong manifest. Bootstrap mới gồm project file, launcher, hai script updater và config.

## Kiểm tra gói và phục hồi

Trước khi sửa game, updater tải vào thư mục tạm và đối chiếu kích thước, SHA-256 của ZIP lẫn từng file bên trong. Nó từ chối đường dẫn thoát thư mục, junction/symlink, file ngoài manifest và đường dẫn dữ liệu người chơi. Cơ chế này kiểm tra tính toàn vẹn theo manifest của Release; không có chữ ký số riêng cho dự án.

Updater kiểm tra game đang chạy và khóa phiên cập nhật để tránh hai tiến trình ghi cùng lúc. Mỗi lần áp dụng đều sao lưu các file sắp thay hoặc xóa vào `gameupdate/backups/txn-...`, ghi journal, rồi thay từng file bằng thao tác thay thế file. `installed.json` chỉ được cập nhật sau các file game.

Nếu ghi lỗi, updater cố phục hồi bản trước. Nếu tiến trình bị tắt giữa chừng, lần chạy kế tiếp phục hồi transaction còn dang dở trước, rồi yêu cầu chạy lại để tiếp tục kiểm tra bản mới. Cần đóng game trong lúc phục hồi. Đây là khả năng phục hồi từ journal, không phải bảo đảm tuyệt đối trước hỏng ổ đĩa hoặc mất cả bản sao lưu.

Khi rollback qua phiên bản có payload QA V4, updater phục hồi lại nội dung web app của payload trước. Nếu rollback về bản trước test.10 không có payload, thư mục V4 đã cài có thể còn lại; nó không tham gia runtime game và dữ liệu tester trong trình duyệt hoặc `evidence/` vẫn được giữ.

Để quay lại lần cập nhật thành công gần nhất, mở PowerShell ở thư mục **bản game** và chạy:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\gameupdate\Update.ps1 -Rollback
```

Nhật ký nằm ở `gameupdate/update.log`. Backup hiện được giữ lại, chưa tự dọn. Không xóa `backups`, `pending.json` khi đang cập nhật hoặc còn yêu cầu phục hồi. Xóa backup cũng làm mất khả năng quay lại transaction tương ứng.

## Đóng gói trên máy tác giả

Từ thư mục dự án:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\Build-Update.ps1 `
  -Version 0.1.0-test.1 `
  -RequiresNewGame `
  -Notes 'Ghi chu cac thay doi can tester kiem tra'
```

Chọn phiên bản SemVer mới cho mỗi bản sẽ công bố. Bỏ `-RequiresNewGame` khi bản sửa tương thích save. `-SourceDirectory` và `-OutputDirectory` cho phép chỉ định nguồn/đích khác. Công cụ từ chối ghi đè thư mục build đã có.

Kết quả mặc định:

```text
dist/wcf-0.1.0-test.1/
  game/                         Bản game giải nén có GameUpdate.bat
  release/
    wcf-update.json             Manifest toàn bộ phiên bản đích
    wcf-core.zip                Runtime và updater
    wcf-data.zip                Database và map
    wcf-graphics-*.zip          Các nhóm ảnh có trong game
    wcf-audio-*.zip             Các nhóm âm thanh có trong game
    wcf-system.zip             Thư viện runtime
    wcf-game-0.1.0-test.1.zip    Bản đầy đủ cho lần tải đầu
    wcf-updater-bootstrap.zip  Thêm updater vào bản game cũ chưa có updater
  build-report.json             Báo cáo build, không phát cho người chơi
```

Các nhóm rỗng không tạo ZIP. Bản đầy đủ chứa config và manifest đã cài. Gói bootstrap chứa `Game.rvproj2`, launcher, hai script updater và config; dùng một lần để thêm hoặc nâng bộ cập nhật trong bản game cũ. Bộ cập nhật chỉ dùng các ZIP nhóm, không tải lại ZIP game đầy đủ.

Build lấy đúng trạng thái file đang có, kể cả sửa đổi chưa commit; `sourceCommit` và `sourceDirty` ghi rõ điều đó. Nó không export/repack script, dựng lại map, thay tọa độ event, chỉnh BGM hoặc sinh lại nội dung web app; từ test.10 nó đóng gói bản V4 hiện có và tạo payload tương thích updater cũ. Nên đóng RPG Maker hoặc ngừng lưu project trong lúc build để nguồn không thay đổi giữa các lần đọc.

`Game.ini` hiện vẫn có `RTP=RPGVXAce`. Công cụ không thu gom RTP từ máy tác giả; bản đóng gói này vẫn yêu cầu RTP RPG Maker VX Ace. Đây chưa phải bản phát hành độc lập với RTP.

Quy trình phát hành: review nội dung bản build, playtest, rồi tạo Release nháp có tag khớp `v<version>` và đính kèm manifest cùng **đầy đủ các ZIP nhóm** của đúng một build. Đối chiếu đủ asset/kích thước/SHA-256 trên GitHub rồi mới công bố. Các file này cần có đủ trong từng Release để người chơi ở bất kỳ phiên bản trước nào cũng cập nhật được. Đính kèm ZIP game đầy đủ cho người tải lần đầu và gói bootstrap cho người chưa có updater. Bản `v0.1.0-test.1` đã thực hiện theo quy trình này.

## Kiểm tra cục bộ, không công bố

Kiểm tra có bản cập nhật từ GitHub, không áp dụng bản mới:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\gameupdate\Update.ps1 -CheckOnly
```

Áp dụng hoặc kiểm tra một build cục bộ vào **bản game thử riêng**:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\gameupdate\Update.ps1 `
  -PackageDirectory 'D:\duong-dan\dist\wcf-0.1.0-test.2\release' -CheckOnly
```

Bỏ `-CheckOnly` để thực sự áp dụng gói cục bộ. `-CheckOnly` không áp dụng phiên bản mới, nhưng vẫn ghi log/lock; nếu có transaction dở từ lần chạy trước, updater vẫn phục hồi trước khi làm việc khác.

Bộ thử tự động:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\Test-GameUpdate.ps1
pwsh -NoProfile -File .\tools\Test-GameUpdate.ps1
```

Các fixture ở `Save/UpdaterQA/<id>/` chứa game giả và kết quả riêng; không dùng save thật, không cần GitHub hoặc chạy game. Bộ thử kiểm tra: build độc lập; tên Unicode và ký tự đặc biệt; giữ dữ liệu người chơi; chỉ tải nhóm thay đổi; xóa file cũ có quản lý; chống hạ phiên bản; rollback thủ công/tự động; gói hỏng; đường dẫn nguy hiểm/junction; khóa file; game đang chạy (tiến trình giả cục bộ); chạy trùng updater; thứ tự SemVer/kênh Release; ngắt tiến trình giữa lần ghi; tự cập nhật updater. Kết quả từng lượt nằm trong `results.json` của fixture.

Đã kiểm tra tải từ Release thật sau khi công bố `v0.1.0-test.1`: tải bootstrap ẩn danh, thêm vào bản game QA cũ chưa có manifest, dùng config kênh tester để phát hiện/tải/cài bản mới, đối chiếu SHA-256 toàn bộ 1.097 file rồi kiểm tra lần sau báo `up-to-date`. Các file save, ItemLibrary, GlobalGallery và thiết lập KUL giữ nguyên. Không chạy updater trên bản game thật của người dùng hoặc thư mục dự án.

Kết quả xác minh ngày 17/11/2026:

- 60 kiểm tra đạt trên Windows PowerShell `5.1.26100.9818` và 60 kiểm tra đạt trên PowerShell `7.6.10`.
- Build cục bộ `dist/wcf-0.1.0-preview.1`: 1.097 file runtime, gồm đủ 79 file Data gốc, chia thành 26 gói cập nhật.
- Đã giải nén/xác minh cả 26 gói; đối chiếu SHA-256 với nguồn và kiểm tra đủ 1.099 entry trong ZIP game đầy đủ (thêm config và manifest đã cài).
- Lượt kiểm tra trước khi công bố trả về chưa có Release phù hợp; đối chiếu sau đó xác nhận 1.097 file game giữ nguyên.
- Audit nguồn xác nhận thứ tự 222 script và các map vẫn giữ nguyên; updater không thay dữ liệu game trong dự án.

Bản preview chứa những sửa đổi game đang có trên máy, có `sourceDirty=true`; đây chỉ là kiểm tra đóng gói, không phải xác nhận toàn bộ nội dung game đã sẵn sàng phát hành.

Web app V4 đổi đường dẫn so với bản V3 phát rời. Nếu trình duyệt không thấy tiến độ cũ ở đường dẫn mới, tester xuất `result.json` trong V3 rồi nhập vào V4. Thao tác này giữ toàn bộ OK, báo lỗi và đề xuất; không xóa V3 trước khi chuyển dữ liệu.

Kết quả phát hành `0.1.0-test.1`:

- Build từ commit `2a8cfd7`, `sourceDirty=false`, có `requiresNewGame=true`.
- 1.097 file runtime, 26 gói cập nhật, 29 asset công bố (manifest, 26 ZIP nhóm, ZIP đầy đủ và bootstrap).
- Đối chiếu từng entry của 26 ZIP nhóm và 1.099 entry ZIP đầy đủ với nguồn; bootstrap có đúng 4 file. Mọi asset trên GitHub có SHA-256 khớp bản build.
- 60 kiểm tra updater cục bộ đạt sau khi thêm bootstrap. Bản game QA thử cập nhật cục bộ rồi rollback thành công; sau đó thử cập nhật từ Release công khai thành công.
- Bằng chứng cục bộ: `Save/ReleaseQA_20261117/build-verification.json`, `github-release-draft.json`, `public-update-verification.json`; không đóng gói hoặc push các dữ liệu QA này.

## File triển khai

| File | Vai trò |
|---|---|
| `GameUpdate.bat` | Điểm chạy cho người chơi bằng Windows PowerShell |
| `gameupdate/Update.ps1` | Chạy module qua bản sao tạm để có thể tự cập nhật |
| `gameupdate/WcfUpdater.psm1` | Chọn Release, kiểm tra gói, áp dụng và phục hồi |
| `gameupdate/config.json` | Repo và kênh cập nhật |
| `tools/Build-Update.ps1` | Tạo game giải nén, ZIP đầy đủ và ZIP cập nhật |
| `tools/Test-GameUpdate.ps1` | Kiểm thử độc lập với game/save thật |
