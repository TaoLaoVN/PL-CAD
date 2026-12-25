# Hướng dẫn sử dụng Lisp Phân Lớp Đất Đắp (PhanLop v2.8.4)

Bộ công cụ gồm:
- `PhanLop.lsp`: Chương trình AutoLISP/Visual LISP chính (tích hợp sẵn cơ chế tự tạo DCL dự phòng nếu không tìm thấy file `.dcl`).
- `PhanLop.dcl`: Giao diện hộp thoại DCL.

---

## 1. Cài đặt

**Cách khuyến nghị (bản cài):**
1. Đóng AutoCAD, chạy `PhanLop-Setup-2.8.4.exe` (không cần quyền admin, cài cho tài khoản Windows hiện tại).
2. Mở lại AutoCAD: tab **Phân Lớp** xuất hiện trên Ribbon, LISP tự nạp mỗi lần khởi động. Không cần `APPLOAD`, không cần nhớ lệnh.

**Cập nhật:** gõ `PLUPDATE` hoặc bấm nút **Cập nhật** (nhóm **Hỗ trợ**). Đồng ý thì công cụ tải bộ cài từ GitHub, đối chiếu mã SHA-256, rồi cài ngay, không cần đóng AutoCAD. Khi báo xong, gõ `PLRELOAD` trong từng bản vẽ đang mở để dùng bản mới; nút ribbon mới (nếu có) hiện sau khi mở lại AutoCAD. Nếu file đang bị khóa, công cụ chờ bạn đóng hết AutoCAD rồi tự cài. Bản 2.8.0 và 2.8.1 vẫn phải đóng AutoCAD khi cập nhật. Mỗi ngày một lần khi mở AutoCAD, công cụ kiểm tra ngầm trên GitHub; có bản mới thì báo ở dòng lệnh trong lần mở bản vẽ kế tiếp. Không có mạng thì bỏ qua. Bản 2.7.0 trở về trước chưa có chức năng này nên phải cài tay một lần.

**AutoCAD hỏi nạp `PhanLop.lsp` mỗi lần mở bản vẽ:** do thư mục cài chưa nằm trong danh sách tin cậy của AutoCAD. Đánh dấu ô **Tin cậy thư mục cài PhanLop** khi cài, hoặc gõ `PLTRUST` rồi bấm Yes. Sau đó mọi file LISP trong đúng thư mục này được nạp mà không hỏi; các thư mục khác không đổi. Nếu chưa tin cậy, PhanLop cũng tự hỏi một lần sau khi được nạp. Gỡ lại trong `OPTIONS` → Files → Trusted Locations.

**Gỡ cài đặt:** Settings → Apps → *PhanLop* → Uninstall (hoặc xóa thư mục `%APPDATA%\Autodesk\ApplicationPlugins\PhanLop.bundle`).

**Cài thủ công (dành cho người phát triển):** chạy `Build-Ribbon.ps1` để cài plugin từ thư mục nguồn; `Make-Release.ps1` để đóng gói lại bản cài.

**Yêu cầu:** AutoCAD bản đầy đủ (không phải LT), Windows 64-bit. Mới chạy thử trên AutoCAD 2027; gói khai báo tương thích từ R19 nhưng **chưa kiểm** trên bản cũ (hộp thoại tiếng Việt cần AutoCAD hỗ trợ DCL Unicode).

> Nếu không thấy tab Ribbon: hãy kiểm tra biến `SECURELOAD` và thư mục `%APPDATA%\Autodesk\ApplicationPlugins\PhanLop.bundle` có tồn tại không, rồi khởi động lại AutoCAD.

---

## 2. Các lệnh sử dụng

| Lệnh | Chức năng |
| :--- | :--- |
| **`PHANLOP`** hoặc **`PLP`** | Mở hộp thoại cấu hình đầy đủ và thực hiện phân lớp (không đè lệnh tắt `PL` của `PLINE`). |
| **`PLQ`** | Chạy nhanh phân lớp theo cấu hình đã lưu gần nhất (không cần mở lại hộp thoại), rất tiện khi làm hàng loạt trắc ngang. |
| **`PLRESET`** | Khôi phục toàn bộ thông số về mặc định ban đầu. |
| **`PLHUUCO`** | Thống kê phạm vi vét hữu cơ nhiều mặt cắt (hatch ANSI37 mặc định): mỗi bên tim một dòng, gồm khoảng cách và cao độ biên gần/xa. |
| **`PLDAONEN`** | Thống kê phạm vi đào nền đường, cùng cách làm với `PLHUUCO` (mặc định hatch ANSI31, màu xanh blue). Có nút "Đào nền đường" trên tab Phân lớp. |
| **`PLAODUONG`** | Chia lớp thi công kết cấu áo đường (sỏi đỏ 2 × 15 cm, cấp phối đá dăm 2 × 20 cm, BTNC19 7 cm, BTNC12.5 5 cm) và xuất bảng thống kê. Có nút "Áo đường" trên tab Phân lớp. |
| **`PLMUONG`** | Lấy số liệu 4 góc hố đào mương (2 đáy, 2 đỉnh: cách tim, cao độ) từ các MCN mương, xuất bảng và CSV; phân lớp đắp 0,2 m cho mặt cắt có đắp. Nút "Số liệu mương", nhóm **Cống ngang**. |
| **`PLRELOAD`** | Nạp lại PhanLop trong bản vẽ đang mở, dùng sau khi `PLUPDATE` báo cập nhật xong. |
| **`PLTRUST`** | Thêm thư mục cài PhanLop vào danh sách tin cậy của AutoCAD (có hỏi trước). |
| **`PLUPDATE`** | Kiểm tra và cập nhật bản mới từ GitHub. Nút "Cập nhật", nhóm **Hỗ trợ**. |

Tab **Phân Lớp** có 3 nhóm: **Đường GT** (các lệnh phân lớp, vét hữu cơ, đào nền, áo đường), **Cống ngang** (`PLMUONG`) và **Hỗ trợ** (`PLUPDATE`).

---

## 3. Giải thích các thông số trên hộp thoại

### Phần 1: Thông số phân lớp
- **Chế độ chia**:
  - `Lớp đều`: Chia toàn bộ vùng chọn theo một chiều dày cố định.
  - `K98 + K95`: Dành riêng cho nền đường giao thông. Phần đỉnh trên cùng có tổng chiều dày `H_K98` sẽ được chia theo chiều dày lớp `K98`; phần bên dưới còn lại sẽ chia theo chiều dày lớp `K95`.
- **Hướng chia**:
  - `Từ dưới lên (Bottom-Up)`: Chia từ đáy vùng đắp lên đỉnh.
  - `Từ trên xuống (Top-Down)`: Chia từ đỉnh xuống đáy.
- **Xử lý lớp lẻ**:
  - `Gộp vào lớp kề nếu < Hmin`: Nếu lớp dư cuối cùng mỏng hơn `Hmin`, tự động gộp vào lớp liền kề để tránh lớp quá mỏng không thi công được.
  - `Giữ nguyên tất cả lớp lẻ`: Giữ nguyên lớp dư dù mỏng hơn `Hmin`.
  - `Chia đều chiều dày các lớp`: Tự động chia đều chiều cao vùng thành `N` lớp bằng nhau (mỗi lớp `<= H_lớp`).

### Phần 2: Đơn vị, Ghi chú & Xuất dữ liệu
- **Đơn vị vẽ**: Chọn đúng hệ đơn vị của bản vẽ (`Mét`, `Milimét`, hoặc `Centimét`) để Lisp quy đổi diện tích ra **m²** chính xác.
- **Số lẻ**: Số chữ số thập phân hiển thị (ví dụ `2` -> `4.50 m2`).
- **Kiểu ghi chú**: Hỗ trợ ghi `Tên lớp + Diện tích`, `Chỉ tên lớp`, `Tên + Độ chặt K + Diện tích`, hoặc `Không ghi chú`. Lisp tự động tìm đoạn rộng nhất của từng lớp để đặt chữ ở chính giữa, không bị nhảy ra ngoài nếu lớp bị tách đôi.
- **Vẽ đường chia**:
  - Từ bản 2.5.8 công cụ chỉ kẻ đường chia lớp và ghi chú; các tùy chọn Tạo Polyline lớp / Tô Hatch bị khóa trong hộp thoại.
  - Kết quả nằm trên các layer riêng: `PL_DUONG_CHIA`, `PL_TEXT`, `PL_BANG_THONG_KE`. **Mỗi lần chạy, công cụ xóa kết quả cũ trên các layer này (chỉ trong Model Space)** sau khi bạn chọn xong đối tượng; có thể hoàn tác bằng `U`.
  - Hỗ trợ các mẫu Hatch phổ biến (`ANSI31`, `ANSI37`, `SOLID`, `NET`) với màu xen kẽ (phân biệt khu vực K98 và K95); tỷ lệ Hatch tự động nhân theo đơn vị vẽ (`m`/`cm`/`mm`).
- **Chèn bảng thống kê CAD**: Tạo `AutoCAD Table` chuẩn gồm các cột `STT | Km | Bên | Tên lớp | Độ chặt | Chiều dày (m) | Bề rộng (m) | Cách tim gần (m) | Cách tim xa (m) | Diện tích (m2)` và dòng **Tổng cộng**.
- **Xuất file CSV/Excel**: Lưu bảng thống kê ra file `.csv` (có dòng `sep=,` ở đầu để Excel mở đúng cột theo mọi thiết lập vùng Windows). Tên gợi ý: `ThongKe_PhanLop_Km<từ>_Km<đến>.csv` (một cọc: `ThongKe_PhanLop_Km<km>.csv`) để không trùng tên giữa các đoạn.

### Lưu ý khi sử dụng
- Lisp cắt phân lớp theo phương ngang song song trục X (tăng theo trục Y của hệ tọa độ WCS), áp dụng cho mặt cắt ngang vẽ trong mặt phẳng XY.

### Phần 3: Phương thức chọn vùng phân lớp
- **Chọn Polyline kín**: Cho phép quét chọn một hoặc nhiều `LWPOLYLINE`/`POLYLINE` kín cùng lúc.
- **Pick điểm bên trong vùng**: Click chuột vào bên trong các vùng kín bất kỳ (tạo bởi nhiều đường giao nhau), Lisp tự động tạo Boundary và phân lớp.

### Chế độ "Chọn Hatch có sẵn"
Dùng cho bản vẽ MCN lớn: chọn các Hatch đắp đất đã có, công cụ tự sinh Polyline biên bằng `HATCHGENERATEBOUNDARY`, phân lớp rồi xóa biên tạm. Không quét toàn bộ bản vẽ như `-BOUNDARY`. Nên thử trên bản sao / bản vẽ nhỏ trước và lưu file trước khi chạy.

---

### Thống kê phạm vi vét hữu cơ / đào nền đường (`PLHUUCO`, `PLDAONEN`)
- Quét nhiều mặt cắt cùng lúc: chọn các hatch, lệnh tự tìm mặt cắt (text "Km"), cọc và dòng MSS để tính cao độ.
- **Quy tắc nhận hatch** (trong hộp thoại, mỗi lệnh một bộ): theo kiểu hatch, màu, layer. Bấm "Chọn hatch mẫu" để lưu quy tắc từ một hatch có sẵn. Hatch trên layer `PL_*` và hatch rỗng luôn bị bỏ qua.
- **Mỗi bên tim một dòng:** các hatch cùng bên được gộp; gần = khoảng cách nhỏ nhất, xa = lớn nhất. Hatch nằm vắt qua tim được cắt tại tim.
- **Cao độ:** `PLHUUCO` lấy điểm cao nhất tại biên; `PLDAONEN` lấy điểm đáy tại biên.
- **Phạm vi:** `PLHUUCO` lấy trọn bề rộng hatch, không giới hạn theo dim. `PLDAONEN` chỉ tính phần hatch nằm trong các dim `PNT-CUT*`; mặt cắt không có dim này thì bỏ qua.
- Hiển thị toàn bộ các mặt cắt trên màn hình trước khi chạy. Có tùy chọn liệt kê cả cọc không có hatch.
- Tên file CSV: `ThongKe_<VetHuuCo|DaoNenDuong>_Km<từ>_Km<đến>.csv`.

---

### Phân lớp kết cấu áo đường (`PLAODUONG`)
- Quét chọn các mặt cắt, **gồm cả text Km**; lệnh tự tìm áo đường hai bên tim. Không cần chọn hatch.
- Sỏi đỏ chia 2 lớp 15 cm, cấp phối đá dăm (CPĐD) chia 2 lớp 20 cm. Mỗi loại: lớp dưới là `L2`, lớp trên là `L1`.
- Hai lớp nhựa, mỗi loại 1 lớp: BTNC19 dày 7 cm, BTNC12.5 dày 5 cm. Phạm vi lấy theo line `BK-CORIDOR` ở độ sâu 0,12 m và 0,05 m dưới mặt đường thiết kế. Bề rộng không tính khe dải phân cách, nên có thể nhỏ hơn (xa − gần).
- Đoạn trên mặt đường cũ chỉ có bù vênh (không vẽ BTNC19 dày 7 cm) không được tính vào BTNC19; lệnh không thống kê bù vênh.
- Phạm vi lấy theo nét vẽ: đáy sỏi đỏ là polyline `BK-TN-TK`, đáy cấp phối là line `BK-CORIDOR` cao hơn 0,30 m. Diện tích = bề rộng × chiều dày lớp.
- Bảng có các cột giống `PHANLOP`; cao độ là cao độ mặt trên của lớp. Số lẻ, chiều cao chữ, đơn vị vẽ và lựa chọn bên Trái/Phải lấy theo cấu hình `PHANLOP`.
- Kết quả nằm trên layer riêng `PL_AD_DUONG_CHIA`, `PL_AD_TEXT`, `PL_AD_BANG`, không bị `PHANLOP` xóa. Chạy lại thì chỉ thay đường chia và tên lớp của các mặt cắt được chọn; bảng cũ phải tự xóa.

### Số liệu mương (`PLMUONG`)
- Quét chọn các MCN mương, gồm text tên cọc/Km, bảng cao độ và các nét layer `cpa`, `tn`, `BK-TN-TK`, `day`, `DBAO`, `3` (dầm, lót đỉnh mái).
- **Mương có tấm đan** (có polyline `cpa`, hoặc "L. Tấm lát" > 0): góc có `cpa` là đào, lấy cạnh ngoài và cao độ đáy hố; góc không có `cpa` là đắp.
  - Đỉnh đắp: lấy giao điểm của nét `day` (mặt dưới tấm lát mái) với đường `tn`, có ghi chú "Đỉnh trái/phải đắp". Hai nét không cắt nhau thì ô ghi **Đắp** và cần kiểm tra.
  - Đáy không có `cpa`: ô ghi **Đắp**.
- **Mương đất**: 4 góc lấy theo polyline `BK-TN-TK` màu đỏ (rộng nhất, đi qua tim). Mặt cắt không có polyline này thì lấy theo bảng và có ghi chú.
- Cao độ quy đổi theo đường `tn` và hàng cao độ tự nhiên tại tim. Cột Ghi chú nêu đỉnh đắp và các mặt cắt cần kiểm tra.
- **Chiều dài nét `day`**: bảng riêng theo từng cọc, gồm bên trái, bên phải và tổng, đo theo nét vẽ trên layer `day` (theo mặt mái nghiêng). Có thêm file `ThongKe_DayMuong...csv`. Bỏ chọn ô **Xuất chiều dài nét day theo cọc** nếu không cần.
  - Một bên có nhiều đoạn thì cộng tất cả, cột Ghi chú nêu từng đoạn; nét vẽ trùng chỉ tính một lần.
  - Mương có tấm đan mà thiếu nét `day` vẫn có dòng, ô để trống và có ghi chú. Mương đất không có nét `day` thì không đưa vào bảng.
- **Phân lớp đắp**: mặt cắt có đắp được tự chia lớp 0,2 m từ đáy lớp lót đỉnh mái xuống, lớp dưới cùng là phần còn lại; phần còn lại mỏng hơn 0,1 m thì gộp vào lớp kề. Phần trên đáy lót là một lớp duy nhất; đánh số L1 từ dưới lên.
  - Bỏ chọn ô **Xuất phân lớp đắp** trong hộp thoại nếu chỉ cần số liệu mương: không vẽ, không xuất bảng/CSV phân lớp đắp; nét phân lớp đã vẽ từ trước được giữ nguyên.
  - Vùng đắp mỗi bên giới hạn bởi taluy `DBAO`, đường `tn` và nét `day`. Taluy vẽ màu vàng trên layer `BK-TN-TK`, `BK-BANG TN-TEXT`, `cpa`, hoặc polyline 2 điểm trên layer `tn` (có ghi chú) cũng được nhận.
  - Đường chia và tên lớp nằm trên layer `PL_MG_DUONG_CHIA`, `PL_MG_TEXT`; chạy lại chỉ thay nét của các mặt cắt được chọn. Bảng thống kê (layer `PL_MG_BANG`) và file `ThongKe_DapMuong...csv` xuất sau bảng số liệu mương.
  - Diện tích đã trừ dầm bê tông và lớp lót ở đỉnh mái (hai hình chữ nhật trên layer `3`). Không tìm thấy dầm/lót thì chia từ đáy lên, không trừ, và có ghi chú. Tổng lệch quá 0,03 m² và quá 3% so với "S. đắp" trong bảng MCN thì có ghi chú kiểm tra.
  - Không khép được vùng (thiếu nét `day`, taluy vẽ sai layer) mà bảng có S. đắp thì ghi chú kiểm tra, không chia lớp.

---

## 4. Giới hạn đã biết

- Mặt cắt vẽ trong mặt phẳng XY (WCS), không hỗ trợ UCS xoay. Từ bản 2.5.x các lớp chạy **song song với mặt trên của vùng đắp** (có thể nghiêng), cắt trong phạm vi các dim `PNT-FILL*` của mặt cắt.
- **Chỉ dim `PNT-FILL*` mới là vùng đắp.** Khi quét chọn kèm text Km (MCN tự động hoặc không áp dụng), mặt cắt không có dim này bị bỏ qua, không phân lớp; dim `PNT-CUT*` và `PNT-XLMDC*` không được tính.
- Các khoảng tìm dim/Km quanh text Km (±42 m ngang, 7,5 m dưới, 3 m trên) tính theo mét và nhân theo Đơn vị vẽ; cần bố cục khung bản vẽ giống bản vẽ mẫu.
- Cung tròn (bulge) của LWPOLYLINE được coi là đoạn thẳng khi lấy đường bao trên.
- Sau mỗi vùng, nếu tổng diện tích các lớp lệch quá 1% so với vùng đắp, công cụ in cảnh báo trên dòng lệnh.
- Vùng chọn phải là Polyline **kín**, không tự cắt nhau (Polyline hở bị bỏ qua). Cung tròn / spline trong biên được xử lý qua Region nên có thể sai số nhỏ.
- Diện tích quy đổi ra m² phụ thuộc cài đặt **Đơn vị vẽ** (mét / milimét / centimét); chọn sai đơn vị sẽ sai diện tích.
- Chế độ chọn Hatch phụ thuộc `HATCHGENERATEBOUNDARY`; Hatch có biên phức tạp có thể không tạo được biên (sẽ báo và bỏ qua).
- Cấu hình lưu trong biến môi trường Windows theo từng người dùng, không theo bản vẽ.
- Mã nguồn là LISP dạng văn bản (không biên dịch/mã hóa).
- Chưa kiểm thử rộng trên nhiều bản AutoCAD và nhiều bản vẽ thực tế; hãy kiểm tra kết quả trước khi dùng cho hồ sơ chính thức.

## MCN điển hình (từ bản 2.5.8)
Trong hộp thoại, ô **MCN điển hình** có các lựa chọn:
- **Tự động theo Km**: khi quét chọn vùng đắp (Polyline hoặc Hatch), quét thêm cả text ghi lý trình (ví dụ `Km9+640` hoặc `9+640,50`). Plugin đọc Km, tra loại MCN rồi áp dụng lớp 0,2 m, K98 20 cm trên cùng. Loại 3 sẽ hỏi điểm ranh giới cát/đất để chia lớp cát K90.
- **Loại 1-5, Siêu cao 1-2**: chọn tay, các ô thông số tự điền.
- **Không áp dụng MCN**: không dùng MCN, dùng đúng thông số trong hộp thoại.
- **Tắt/bật từng loại MCN**: lệnh `PLMCNOFF`, nhập mã loại cần tắt (vd `3,SC2`; nhập `-` để bật lại tất cả). Loại bị tắt không còn được tự nhận theo Km và không áp dụng khi chọn trong hộp thoại. Cài đặt lưu theo máy.

Nên quét từng nhóm cùng một loại MCN. Vùng đắp phải dừng ở đáy lớp sỏi đỏ. Lý trình Km7+255,06 → 7+280,76 chưa thuộc loại nào.
