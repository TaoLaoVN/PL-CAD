# Nhật ký thay đổi

## Chưa phát hành

- PLMUONG: them bang chieu dai net day theo tung coc (trai, phai, tong) va CSV ThongKe_DayMuong; tat / bat bang o "Xuat chieu dai net day theo coc" trong hop thoai.

## 2.8.3

- Het bi AutoCAD hoi nap PhanLop.lsp moi lan mo ban ve: bo cai them o chon "Tin cay thu muc cai PhanLop" (mac dinh tat), them lenh PLTRUST; neu thu muc chua duoc tin cay thi PhanLop hoi 1 lan. Chi them khi nguoi dung dong y; go cai dat thi go luon khoi danh sach.

## 2.8.2

- PLUPDATE: cai ngay khi AutoCAD con mo, xong go PLRELOAD trong tung ban ve dang mo de dung ban moi. File bi khoa thi cho dong AutoCAD nhu truoc. Len 2.8.2 tu 2.8.0 / 2.8.1 van phai dong AutoCAD.
- PLRELOAD: uu tien nap ban da cai (truoc day co the nap nham PhanLop.lsp nam canh ban ve).

## 2.8.1

- PLMUONG: phan lop dap gop lop du mong hon 0.10 m vao lop ke, dung chung cach chia voi PHANLOP (truoc day giu nguyen lop mong).
- PLMUONG: hop thoai them o "Xuat phan lop dap (duong chia, bang, CSV)", mac dinh bat; tat thi chi xuat so lieu muong va giu nguyen net phan lop da ve.

## 2.8.0

- Them lenh PLUPDATE va nut ribbon "Cap nhat" (nhom "Ho tro"): xem thay doi, tai Setup tu GitHub, doi chieu SHA-256, tu cai sau khi dong AutoCAD.
- Khi mo AutoCAD: kiem tra ngam ban moi toi da 1 lan/ngay, co ban moi thi bao o dong lenh. Ban 2.7.0 tro ve truoc van phai cai tay 1 lan.
- Them lenh PLMUONG va nut ribbon "So lieu muong": quet cac MCN muong (text "Coc: ...\PKm: ...", bang CAO DO THIET KE / K/C LE THIET KE / CD TU NHIEN), xuat CSV moi coc: 2 diem day dao + 2 diem dinh dao (cach tim, cao do), B day dao, B dinh dao, CD day muong TK, L tam lat; cot Ghi chu danh dau MCN khac 5 diem / thieu so lieu.
- PLMUONG chay giong PLHUUCO/PLDAONEN: hop thoai tuy chon (chen bang CAD layer PL_BANG_MUONG, xuat CSV, so le, chieu cao chu) -> quet chon -> chon diem dat bang -> luu CSV.
- PLMUONG xac dinh 4 goc theo loai muong: muong co tam dan (co polyline cpa hoac L.Tam lat > 0): goc nao co cpa la dao (canh ngoai day ho + cao do day ho), goc khong co cpa ghi "Dap"; muong dat: lay 4 goc cua polyline BK-TN-TK mau do. Khong co BK-TN-TK thi lay theo bang va ghi chu.
- PLMUONG: dinh thuoc dap (khong co cpa) lay giao diem cua net layer day (mat duoi tam lat mai) voi duong tn, co ghi chu; hai net khong cat nhau thi van ghi "Dap" va bao kiem tra.
- PLMUONG: phan lop dap cho mat cat co dap. Vung dap = taluy DBAO - tn - day, tru dam va lot dinh mai (layer 3); duong chia lay moc day lot, cach deu 0.2 m xuong duoi, lop duoi cung la phan du, phan tren day lot la 1 lop duy nhat; ve duong chia + ten lop (PL_MG_DUONG_CHIA, PL_MG_TEXT), bang (PL_MG_BANG) va CSV ThongKe_DapMuong; doi chieu voi S. dap trong bang MCN, lech thi ghi chu.
- Bo tinh ho dao theo 3 thong so (ha day, mo rong, day lop mai) va bo cac o nay khoi hop thoai PLMUONG.
- Sua loi PLMUONG: "no function definition: PL:MGCELLS"; sai cao do khi duong tn bi ve thanh nhieu doan; lay nham net xien cpa lam dinh dao.
- Ribbon chia nhom: "Duong GT" (cac nut cu), "Cong ngang" (So lieu muong) va "Ho tro" (Cap nhat).
- Ten CSV: ThongKe_MuongMCN_Km<tu>_Km<den>.csv.

## 2.7.0

- Them lenh PLAODUONG va nut ribbon "Ao duong": chia lop soi do (2 x 15 cm) va cap phoi da dam (2 x 20 cm), BTNC19 (7 cm), BTNC12.5 (5 cm), xuat bang thong ke giong PHANLOP.
- PHANLOP: chi dim layer PNT-FILL* moi la vung dap (truoc day gop ca PNT-CUT, PNT-XLMDC). Mat cat co Km ma khong co dim PNT-FILL thi bo qua. Doc dim tren toan Model Space, khong phu thuoc vung dang hien thi.
- PLDAONEN: pham vi = phan hatch nam trong cac dim PNT-CUT* (truoc day chi loc hatch, khong cat theo dim); mat cat khong co dim nay thi bo qua. PLHUUCO lay tron be rong hatch, khong gioi han theo dim.
- PHANLOP: doc cao do MSS 1 lan cho ca luot chay (cung cach voi PLHUUCO), tranh thieu / sai cao do khi chon nhieu mat cat.
- Sua loi PLHUUCO / PLDAONEN mat cot cao do, chay rat cham hoac khong ra du lieu khi chon nhieu mat cat (vuot gioi han so tap chon cua AutoCAD).
- Sua loi mat cat lay nham dim cua mat cat ngay ben duoi (tim dim toi 7.5 m duoi text Km thay vi 15 m).
- Sua loi PHANLOP, PLHUUCO, PLDAONEN khong mo duoc hop thoai khi AutoCAD khong tim thay PhanLop.dcl: DCL du phong bi ngat dong trong danh sach "Xuat bang/CSV" va bi ghi bang UTF-16 (nay la UTF-8).

## 2.6.2

- Them lenh PLDAONEN va nut ribbon "Dao nen duong": thong ke pham vi dao nen duong, cung cach lam voi PLHUUCO (mac dinh hatch ANSI31, mau blue).
- Them quy tac nhan hatch cho PLHUUCO/PLDAONEN (kieu, mau, layer) va nut "Chon hatch mau" de luu quy tac.
- Ten CSV: ThongKe_<VetHuuCo|DaoNenDuong>_Km<tu>_Km<den>.csv.
- Gop thanh 1 dong moi ben tim cho moi coc (gan = nho nhat, xa = lon nhat).
- PLDAONEN: cao do lay tai diem day cua hatch o bien; chi nhan hatch chong len pham vi dim layer PNT-CUT*.
- Bo qua hatch rong (dien tich 0).

## 2.6.1

- Them cot "Ten coc" (sau STT) vao bang thong ke CAD va CSV, doc tu dong "Coc: C1" trong text mat cat (de trong neu khong co).
- Sua loi xuat CSV mat dau tieng Viet (hien dau ?): xuat UTF-16 (phan cach tab) qua PowerShell de Excel doc dung dau.

## 2.6.0

- Them 2 cot "Cao do gan/xa" (ben canh chieu day): cao do mat tren lop tai vi tri cach tim gan va xa, tinh tu text "MSS: +x.xx" cua mat cat. Cao do goc lay theo canh tren 3DFACE ngay duoi text MSS (khong co thi lay Y cua text).
- Them tuy chon "Danh so lop rieng theo tung loai do chat" (num_per_k): K95 -> Lop 1,2,3; K98 -> Lop 1,2... (ket hop duoc voi danh so tu tren xuong).

- Bang thong ke CAD va CSV sap xep theo ly trinh tang dan.

- Tieu de bang thong ke CAD them ly trinh cua doan duoc xuat (Km a ~ b).

- Tuy chon "Xuat bang/CSV": ca hai ben / chi ben Trai / chi ben Phai (loc bang CAD, CSV va tong ket).

- Doi chieu Civil: so sanh tung hatch voi tung dong text (canh bao khi lech >1% hoac thieu hatch), thay cho so sanh tong cac lop.
- Them 3 kieu ghi chu tai tung lop: ten + chieu day, ten + be rong, ten + khoang cach toi tim (T/P).
- Neu text bang dien tich khong khop hatch nao (<0.01) thi lay hatch gan nhat (lech <=25%).

## 2.5.9
- Chia lop song song mat tren cua vung dap (duong bao tren), cat theo khoang dim PNT-*.
- PLQ/PHANLOP chi xoa doi tuong cu (layer PL_*) trong Model Space, sau khi chon xong va nam trong Undo.
- Sua cat K90 (MCN loai 3): quy doi diem pick theo do sau cua vung dap.
- Khoa tuy chon Boundary/Hatch (tool chi ke duong chia lop); bo ma chet.
- Doc dung polyline 3D/POLYLINE; khoang cach khung ban ve nhan theo don vi ve.
- Nhanh hon: dung san 2 nua mat phang trai/phai 1 lan cho moi vung, thay vi moi lop.
- CSV boc nhay kep khi o co dau phay; canh bao neu tong dien tich cac lop lech >1% so voi vung dap.

## 2.5.8
- Truoc khi chay, tu dong xoa cac doi tuong cu do tool tao (layer PL_DUONG_CHIA, PL_BOUNDARY, PL_HATCH, PL_TEXT, PL_BANG_THONG_KE).

## 2.5.7
- Duong chia lop (PL_DUONG_CHIA) duoc keo dai ra 2 ben va cat tai giao diem voi bien vung dap.

## 2.5.6
- Khong ve vung kin/hatch nua, chi ke duong chia lop: offset bien duoi BK-CORIDOR (trong pham vi dim PNT-FILL) xuong theo be day tung lop, duong ke song song voi duong coridor.
- Neu khong thay BK-CORIDOR thi ke duong ngang nhu cu.

## 2.5.5
- Tim day BK-CORIDOR bang cach cat tung doan theo dai X cua vung dap (khong chi xet diem dau cuoi), sua loi 'khong thay BK-CORIDOR'.

## 2.5.4
- Vung dap duoc keo dinh len toi day BK-CORIDOR ngay phia tren (trong X cua vung dap, cao toi da 4 m), roi moi chia lop tai cho do.

## 2.5.3
- Chia lop ngay tai vi tri vung dap that, khong dich xuong day BK-CORIDOR nua (ket qua nam tren cac layer rieng PL_*).

## 2.5.2
- Phạm vi phân lớp = hợp bề rộng X của các dim PNT-CUT / PNT-FILL / PNT-XLMDC của mặt cắt; chỉ quét BK-CORIDOR trong phạm vi này (bỏ qua phần vỉa hè). Không có dim thì dùng bề rộng vùng đắp.

## 2.5.1
- Phạm vi quét BK-CORIDOR giới hạn theo từng vùng đắp (bề rộng X của hatch, mở rộng theo dim layer PNT-FILL* chồng lên vùng đó), không quét cả mặt cắt nữa.

## 2.5.0
- Phân lớp lấy **đáy BK-CORIDOR (Y thấp nhất)** của từng mặt cắt làm đỉnh chia lớp; vùng đắp được dịch xuống theo chiều cao đắp. Nếu không thấy BK-CORIDOR thì chia theo đỉnh hatch như cũ.

## 2.4.3
- Bỏ cột **Đáy** và **Đỉnh** (đang hiện tọa độ Y bản vẽ, không phải cao độ) khỏi bảng CAD và CSV.

## 2.4.2
- Bỏ cột **Vùng** khỏi bảng CAD và CSV.

## 2.4.1
- Sửa lỗi "no function definition: NTHCDR" khi chạy phân lớp nhiều mặt cắt.

## 2.4.0
- Bảng thống kê tách **trái tuyến / phải tuyến** (tim cọc = vị trí text Km), mỗi bên một dòng riêng cho từng lớp.
- Thêm cột **Bề rộng**, **Cách tim gần**, **Cách tim xa** (khoảng cách từ 2 đầu bề rộng đến tim cọc). Áp dụng cho bảng CAD và CSV.

## 2.3.1
- Bảng kết quả (bảng CAD và CSV) có thêm cột **Km** cho từng mặt cắt.

## 2.3.0 (2026-12-15)
- Quét nhiều mặt cắt cùng lúc: đọc text "Km" của từng mặt cắt, gán hatch và bảng diện tích cho đúng cọc, rồi áp dụng loại MCN riêng cho từng cọc (không còn dùng một Km cho tất cả).

## 2.2.5 (2026-12-15)
- Sửa lỗi lệnh PLRELOAD báo "bad argument type: stringp T".

## 2.2.4 (2026-12-15)
- Sửa lỗi treo khi phân lớp từ Hatch: đọc biên hatch trực tiếp, không dùng lệnh HATCHGENERATEBOUNDARY. Hiện tiến độ từng hatch.

## 2.2.3 (2026-12-15)
- Thêm lệnh **PLRELOAD**: nạp lại plugin ngay trong AutoCAD, không cần khởi động lại sau khi cập nhật.

## 2.2.2 (2026-12-15)
- Sửa lỗi không chạy được trên mặt cắt Civil 3D (đường mặt đất/thiết kế là polyline hở): chế độ chọn Polyline nay nhận cả Hatch + text bảng diện tích.
- Tự tìm vùng đắp: đọc các dòng "S. Đắp đất Cx" trong bảng diện tích, chọn các hatch có diện tích khớp rồi phân lớp. Có thể quét cả mặt cắt (đường, hatch, text) mà không cần chọn riêng vùng đắp.

## 2.2.1 (2026-12-15)
- Hộp thoại có ô **MCN điển hình**: Tự động theo Km / Loại 1-5 / Siêu cao 1-2 / Thủ công. Chọn loại thì các ô chiều dày, K98 tự điền (vẫn sửa được).
- Chế độ **Tự động**: khi quét chọn Polyline/Hatch, quét kèm các text ghi lý trình (Km) thì plugin tự đọc Km, tra loại MCN và áp dụng. Không thấy Km thì dùng thông số trong hộp thoại.
- Vùng chọn chứa nhiều loại MCN: dùng loại của Km đầu tiên và cảnh báo, nên quét từng nhóm cùng loại.

## 2.2.0 (2026-12-15)
- Thêm lệnh **PLMCN**: chọn MCN điển hình theo lý trình hoặc mã loại (1, 2, 3, 4, 5, SC1, SC2), tự đặt lớp đắp 0,2 m, K98 20 cm trên cùng.
- Loại 3 (nền đất yếu): lớp cát K90 từ đáy hố đào đến ranh giới cát/đất, phần trên theo loại 1.
- Chưa tự cắt vùng đắp theo đáy sỏi đỏ và chưa tự đọc lý trình từ mặt cắt; lý trình Km7+255,06 → 7+280,76 chưa thuộc loại nào.

## 2.1.0 (2026-12-15)
- Thêm plugin AutoCAD dạng bundle: tự nạp LISP khi khởi động, tab Ribbon **Phân Lớp** (Phân lớp / Chạy nhanh / Khôi phục).
- Thêm bản cài `PhanLop-Setup-2.1.0.exe` (Inno Setup, không cần admin).
- Việt hóa có dấu: hộp thoại, DCL dự phòng, dòng nhắc lệnh, cảnh báo, hộp thoại lưu file.
- Xuất CSV bằng UTF-8 có BOM để Excel hiển thị đúng tiếng Việt.
- Cập nhật hướng dẫn, bổ sung mục giới hạn đã biết.

## 2.0.0
- Phiên bản LISP gốc: hộp thoại DCL, chia lớp K95/K98, hatch, bảng thống kê, xuất CSV.
