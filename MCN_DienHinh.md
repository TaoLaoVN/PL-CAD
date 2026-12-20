# MCN điển hình – ĐT.748

Nguồn: bản vẽ "DT.748.TRAC NGANG CHI TIET KM8-KM10 - 26.7.2022.dwg", mặt cắt đại diện trong model space (khoảng X 608000, Y 1234500). Chữ gốc dùng font VNI, đã giải mã bằng tay; cần đối chiếu lại trên màn hình.

## Loại 1 (Hbv ≤ 15 cm)

**Phạm vi áp dụng:** Km5+173,31 → Km7+160 và Km7+400 → Km9+640.

Kết cấu từ trên xuống (đơn vị cm):

| # | Lớp | Dày | Độ chặt |
|---|---|---|---|
| 1 | BTNC12.5 | 5 | K≥0,98 |
| 2 | BTNC19 | 7 | K≥0,98 |
| 3 | Cấp phối đá dăm loại 1 | 40 | K≥0,98 |
| 4 | Đất sỏi đỏ | 30 | K≥0,98 |
| 5 | Đắp nền đất cấp 3 | phân lớp 20 cm | 20 cm trên cùng K≥0,98, còn lại K≥0,95 |

- Vét hữu cơ dày 20 cm, đắp lại bằng đất cấp 3 K≥0,95.
- Dốc ngang mặt đường i = 2,0%; ta-luy 1:1,5.
- Đáy kết cấu áo đường = đáy lớp sỏi đỏ (polyline `BK-TN-TK`, dưới đáy cấp phối 0,30 m).
- Ba lớp trên (nhựa, nhựa, cấp phối) ngăn bằng line layer `BK-CORIDOR`.

Quy tắc phân lớp cho PhanLop: từ mặt đất cũ lên đáy sỏi đỏ, mỗi lớp 0,2 m; lớp trên cùng = K98, các lớp dưới = K95.

Chưa xác nhận: ảnh hưởng của Hbv ≤ 15 cm lên phân lớp đắp.

**Nhận biết phạm vi kết cấu áo đường trong bản vẽ** (đã kiểm tra 225 mặt cắt Km5–Km8):
- Mặt đường thiết kế: polyline `BK-TN-TK` dài nhất, chạy qua tim.
- Đáy áo đường: hai polyline `BK-TN-TK` khác (trái, phải), phần gần nằm ngang và thấp hơn mặt đường hơn 0,5 m (thường 0,82 m). Khoảng X của phần này là phạm vi áo đường làm mới.
- Ranh giới các lớp: line `BK-CORIDOR` ở độ sâu 0,05 / 0,12 / 0,52 m.
- Biên gần tim lấy theo nét đáy CPĐD dài nhất (line `BK-CORIDOR` cao hơn đáy sỏi đỏ 0,30 m); biên xa lấy theo polyline đáy. Cách này cho diện tích sỏi đỏ đúng bằng dòng "S. Đất sỏi đỏ ND" ở cả 225 mặt cắt.
- Không dùng dim `PNT-CUT*` + `PNT-FILL*` để lấy phạm vi áo đường: 11 mặt cắt đầu cầu Km7+200 → Km7+340 có áo đường vào tới mép dải phân cách (1,30 m), rộng hơn dim.

## Loại 2 (Hbv = 15 ~ 65 cm)

**Phạm vi áp dụng (đoạn đầu cầu):** Km7+160 → Km7+200; Km7+340 → Km7+400. (Đoạn Km9+640 → Km9+700 trước đây thuộc loại 2 nay thuộc loại 5.)

Kết cấu mới (đường hiện hữu rộng TB 7,0 m, tỉ lệ bản vẽ 1/150), từ trên xuống:

| # | Lớp | Dày | Độ chặt |
|---|---|---|---|
| 1 | BTNC12.5 | 5 cm | K≥0,98 |
| 2 | BTNC19 | 7 cm | K≥0,98 |
| 3 | Cấp phối đá dăm loại 1 | 40 cm | K≥0,98 |
| 4 | Đất sỏi đỏ | 30 cm | K≥0,98 |
| 5 | Đắp nền đất cấp 3 | phân lớp 20 cm | 20 cm trên cùng K≥0,98, còn lại K≥0,95 |

- Khác loại 1: có bù vênh bằng cấp phối đá dăm loại 1 (H = 15 ~ 65 cm) lu lèn K≥0,98 trên đường hiện hữu; cày sọc tạo nhám mặt đường hiện hữu; vá đắp nền bên lề bằng đất cấp 2 K≥0,95.
- Vét hữu cơ dày 20 cm, đắp lại bằng đất cấp 3 K≥0,95; i = 2,0%; ta-luy 1:1,5 (giống loại 1).
- Chưa xác nhận: đáy áo đường ở đoạn bù vênh có vẫn là đáy sỏi đỏ không.

## Loại 3 (Hbv > 65 cm)

**Phạm vi áp dụng (đoạn đầu cầu):** Km7+214,06 → Km7+255,06.

Ghi chú đọc được (đường hiện hữu rộng TB 7,0 m, tỉ lệ 1/150):
- Đào vét đến cao độ +1,40.
- Đóng cừ tràm Ø8–10, L = 3,0–4,5 m.
- Vải địa kỹ thuật phân ly, R ≥ 12 kN/m.
- Đắp lại bằng **cát**, K > 0,90.
- Trồng cỏ tiêu chuẩn 16 cây/m²; ta-luy 1:1,5; i = 2,0%.
- Không thấy ghi chú phân lớp K95/K98 trong vùng đã chọn, nên PhanLop (K95/K98) có thể không áp dụng cho loại này.

## Loại 4 (Hbv > 65 cm)

**Phạm vi áp dụng (đoạn đầu cầu):** Km7+200 → Km7+214,06 và Km7+280,76 → Km7+340.

Kết cấu giống loại 1 (đường hiện hữu rộng TB 7,0 m, tỉ lệ 1/150), từ trên xuống:
- BTNC12.5 dày 5 cm, K≥0,98.
- BTNC19 dày 7 cm, K≥0,98.
- Cấp phối đá dăm loại 1 dày 40 cm, K≥0,98.
- Đất sỏi đỏ dày 30 cm, K≥0,98.
- Đắp nền đất cấp 3 K≥0,95, 20 cm trên cùng K≥0,98 (lề: đất cấp 2 K≥0,95).
- Vét hữu cơ dày 20 cm, đắp lại bằng đất cấp 3 K≥0,95; i = 2,0%; ta-luy 1:1,5.
- Khác loại 1 ở chiều cao bó vỉa (Hbv > 65 cm), không có bù vênh.

> Ghi chú của người dùng về loại 3: đây là nền đất yếu; đào vét xuống, đóng cừ tràm rồi đắp lại.
> Chưa xác định: phân lớp 0,2 m cho phần đắp lại bằng cát (K>0,90) hay không; phần nền từ đáy sỏi đỏ trở lên có K95/K98 như loại 1 không.

> Xác nhận loại 3: phần cát đắp lại chia lớp 0,2 m, nhãn K90; phần phía trên (đến đáy sỏi đỏ) giống loại 1 (đất cấp 3 K95, 20 cm trên cùng K98).

## Loại 5 (Hbv trái > 65 cm; Hbv phải ≤ 65 cm)

**Phạm vi áp dụng:** Km9+640 → Km10+99,48.

Kết cấu và quy tắc K98/K95 giống loại 1/2 (BTNC12.5 5 cm, BTNC19 7 cm, CPĐD loại 1 40 cm, sỏi đỏ 30 cm, nền đất cấp 3 K95 với 20 cm trên cùng K98; vét hữu cơ 20 cm). Có bù vênh CPĐD loại 1 (H = 15~65 cm) K≥0,98 và cày sọc mặt đường hiện hữu. Loại bất đối xứng: chiều cao bó vỉa trái khác phải.

## Siêu cao loại 1

**Phạm vi áp dụng:** Km7+782,40 → Km7+920,63 và Km8+621,33 → Km8+789,72.

Kết cấu và quy tắc K95/K98 như loại 1 (BTNC12.5 5 cm, BTNC19 7 cm, CPĐD loại 1 40 cm, sỏi đỏ 30 cm, nền đất cấp 3 K95 với 20 cm trên cùng K98; vét hữu cơ 20 cm). Một bên i = 2,0%, bên còn lại i = "siêu cao" (không ghi số cố định, thay đổi theo từng mặt cắt). Có tăng cường/bù vênh bằng BTNC. Có chi tiết giáp nối KCAĐ.

## Siêu cao loại 2

**Phạm vi áp dụng:** Km9+775,93 → Km10+53,47 (đã xác nhận; bản vẽ ghi nhầm "Km9+53,47").

Kết cấu mặt đường giống siêu cao loại 1 (BTNC12.5 5 cm, BTNC19 7 cm, CPĐD loại 1 40 cm, sỏi đỏ 30 cm; tăng cường/bù vênh BTNC). Khác: đắp nền bằng **đất cấp 2 K≥0,95**, không thấy ghi chú "20 cm trên cùng K98"; vét hữu cơ dày 20 cm đắp lại và **đào khuôn nền đường đến cao độ thiết kế** (có thể là mặt cắt đào). Một bên i = 2,0%, bên kia i = siêu cao.
