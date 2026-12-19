# Hướng dẫn sử dụng Lisp Phân Lớp Đất Đắp (PhanLop v2.6.1)

Bộ công cụ gồm:
- `PhanLop.lsp`: Chương trình AutoLISP/Visual LISP chính (tích hợp sẵn cơ chế tự tạo DCL dự phòng nếu không tìm thấy file `.dcl`).
- `PhanLop.dcl`: Giao diện hộp thoại DCL.

---

## 1. Cài đặt

**Cách khuyến nghị (bản cài):**
1. Đóng AutoCAD, chạy `PhanLop-Setup-2.6.1.exe` (không cần quyền admin, cài cho tài khoản Windows hiện tại).
2. Mở lại AutoCAD: tab **Phân Lớp** xuất hiện trên Ribbon, LISP tự nạp mỗi lần khởi động. Không cần `APPLOAD`, không cần nhớ lệnh.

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
- **`PLDAONEN`:** nếu mặt cắt có dim layer `PNT-CUT*` thì chỉ nhận hatch chồng lên phạm vi các dim đó.
- Hiển thị toàn bộ các mặt cắt trên màn hình trước khi chạy. Có tùy chọn liệt kê cả cọc không có hatch.
- Tên file CSV: `ThongKe_<VetHuuCo|DaoNenDuong>_Km<từ>_Km<đến>.csv`.

---

## 4. Giới hạn đã biết

- Mặt cắt vẽ trong mặt phẳng XY (WCS), không hỗ trợ UCS xoay. Từ bản 2.5.x các lớp chạy **song song với mặt trên của vùng đắp** (có thể nghiêng), cắt trong phạm vi các dim `PNT-*` của mặt cắt.
- Các khoảng tìm dim/Km quanh text Km (±42 m ngang, 15 m dưới, 3 m trên) tính theo mét và nhân theo Đơn vị vẽ; cần bố cục khung bản vẽ giống bản vẽ mẫu.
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
