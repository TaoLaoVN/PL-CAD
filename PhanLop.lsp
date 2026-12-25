;;; ============================================================================
;;; PhanLop.lsp - Lisp Phan Lop Dat Dap Chuyen Nghiep (K95 / K98) - v2.8.4
;;; Tinh nang:
;;;   - Giao dien DCL truc quan, luu cau hinh tu dong
;;;   - Ho tro chia lop deu hoac K98 (dinh) + K95 (duoi)
;;;   - Xu ly lop le linh hoat (Gop / Giu nguyen / Chia deu)
;;;   - Ho tro chon nhieu Polyline kin hoac Pick diem tao Boundary
;;;   - Tu dong ve duong chia, tao Boundary Polyline, to Hatch xen ke
;;;   - Danh so lop & ghi dien tich tai tam vung rong nhat cua tung lop
;;;   - Xuat bang thong ke AutoCAD Table & xuat file CSV/Excel
;;; Lenh:
;;;   - PHANLOP (hoac PLP) : Mo hop thoai cau hinh va thuc hien
;;;   - PLAODUONG            : Chia lop thi cong ket cau ao duong (soi do 2x15cm, cap phoi 2x20cm, BTNC19 7cm, BTNC12.5 5cm) + bang thong ke
;;;   - PLQ                : Chay nhanh theo cau hinh gan nhat
;;;   - PLRESET            : Khoi phuc cau hinh mac dinh
;;;   - PLUPDATE           : Kiem tra va cap nhat ban moi tu GitHub
;;;   - PLTRUST            : Them thu muc cai PhanLop vao danh sach tin cay cua AutoCAD (het bi hoi khi mo ban ve)
;;; Luu y:
;;;   - Phan lop cat theo phuong ngang song song truc X (tang theo truc Y cua WCS),
;;;     ap dung cho mat cat ngang ve trong mat phang XY.
;;; ============================================================================

(vl-load-com)
(setq *PL:VER* "2.8.4")

;;; ----------------------------------------------------------------------------
;;; 1. CAU HINH MAC DINH & LUU TRU
;;; ----------------------------------------------------------------------------
(defun PL:DefaultConfig ()
  (list
    (cons "mode_k"       1)       ; 0 = Lop deu, 1 = K98 + K95
    (cons "h_k95"        0.25)    ; Chieu day lop thuong / K95 (m)
    (cons "total_k98"    0.50)    ; Tong chieu day khu K98 dinh (m)
    (cons "h_k98"        0.25)    ; Chieu day moi lop K98 (m)
    (cons "dir_mode"     0)       ; 0 = Tu duoi len, 1 = Tu tren xuong
    (cons "rem_mode"     0)       ; 0 = Gop neu < Hmin, 1 = Giu nguyen, 2 = Chia deu
    (cons "h_min"        0.10)    ; Chieu day toi thieu (m)
    (cons "unit_mode"    0)       ; 0 = m, 1 = mm, 2 = cm
    (cons "prec"         2)       ; So chu so thap phan
    (cons "prefix"       "L\U+1EDBp ")  ; Tien to ten lop
    (cons "txt_h"        0.20)    ; Chieu cao chu
    (cons "label_fmt"    0)       ; 0 = Ten + S, 1 = Chi ten, 2 = Ten + K + S, 3 = Khong ghi
    (cons "num_per_k"    0)       ; 1 = Danh so lop rieng theo tung loai do chat
    (cons "num_top_down" 0)       ; 0 = Danh so tu duoi len, 1 = Tu tren xuong
    (cons "draw_line"    1)       ; 1 = Ve duong chia ngang
    (cons "draw_bnd"     0)       ; 1 = Tao Polyline kin tung lop
    (cons "draw_hatch"   1)       ; 1 = To Hatch xen ke
    (cons "hatch_pat"    0)       ; 0=ANSI31, 1=ANSI37, 2=SOLID, 3=NET
    (cons "hatch_scl"    1.0)     ; Ty le Hatch
    (cons "out_table"    1)       ; 1 = Chen bang thong ke CAD
    (cons "out_csv"      0)       ; 1 = Xuat file CSV
    (cons "list_empty"   0)       ; 1 = liet ke ca coc/mat cat khong co lop trong bang + CSV
    (cons "out_side"     0)     ; 0 = ca hai ben, 1 = chi ben Trai, 2 = chi ben Phai (bang CAD + CSV)
    (cons "mcn_type"     0)       ; 0 = tu dong theo Km, 1..7 = loai trong PL:MCN-TABLE, 8 = thu cong
    (cons "sel_mode"     0)       ; 0 = Chon Polyline, 1 = Pick diem
    (cons "hc_all"       0)       ; PLHUUCO: 1 = liet ke ca coc khong co vet huu co
    (cons "hc_table"     1)       ; PLHUUCO: 1 = chen bang CAD
    (cons "hc_csv"       0)       ; PLHUUCO: 1 = xuat CSV
    (cons "mg_table"     1)       ; PLMUONG: 1 = chen bang CAD
    (cons "mg_csv"       1)       ; PLMUONG: 1 = xuat CSV
    (cons "mg_fill"      1)       ; PLMUONG: 1 = phan lop dap (duong chia, bang, CSV)
    (cons "mg_day"       1)       ; PLMUONG: 1 = bang chieu dai net day theo coc (bang, CSV)
    ;; Quy tac nhan hatch (r1_ = PLHUUCO, r2_ = PLDAONEN): kieu / mau / layer, moi tieu chi co co bat-tat
    (cons "r1_pat"       "ANSI37") (cons "r1_pat_on" 1) (cons "r1_col" "")        (cons "r1_col_on" 0) (cons "r1_lay" "") (cons "r1_lay_on" 0)
    (cons "r2_pat"       "ANSI31") (cons "r2_pat_on" 1) (cons "r2_col" "ACI:5")   (cons "r2_col_on" 1) (cons "r2_lay" "") (cons "r2_lay_on" 0)
  )
)

(setq *PL:DEFCFG* nil)
(defun PL:GetCfg (key / it)
  ;; Khoa chua co trong *PL:CFG* (nap lai ban moi trong cung phien) -> lay gia tri mac dinh
  ;; (cache bang mac dinh: ham nay duoc goi rat nhieu lan trong vong lap)
  (if (setq it (assoc key *PL:CFG*))
    (cdr it)
    (progn
      (if (null *PL:DEFCFG*) (setq *PL:DEFCFG* (PL:DefaultConfig)))
      (cdr (assoc key *PL:DEFCFG*))
    )
  )
)

(defun PL:SetCfg (key val)
  (if (assoc key *PL:CFG*)
    (setq *PL:CFG* (subst (cons key val) (assoc key *PL:CFG*) *PL:CFG*))
    (setq *PL:CFG* (append *PL:CFG* (list (cons key val))))
  )
)

(defun PL:SaveConfigToEnv (/ item val)
  (foreach item *PL:CFG*
    (setq val (cdr item))
    (setenv (strcat "PL_CFG_" (car item))
      (cond
        ((= (type val) 'INT) (itoa val))
        ((= (type val) 'REAL) (rtos val 2 6))
        ((= (type val) 'STR) val)
        (T "")
      )
    )
  )
)

(defun PL:LoadConfigFromEnv (/ def item key raw typ)
  (setq def (PL:DefaultConfig))
  (setq *PL:CFG* nil)
  (foreach item def
    (setq key (car item))
    (setq typ (type (cdr item)))
    (setq raw (getenv (strcat "PL_CFG_" key)))
    (if (if (= typ 'STR) raw (and raw (/= raw "")))
      (setq *PL:CFG*
        (append *PL:CFG*
          (list
            (cons key
              (cond
                ((= typ 'INT) (atoi raw))
                ((= typ 'REAL) (atof raw))
                (T raw)
              )
            )
          )
        )
      )
      (setq *PL:CFG* (append *PL:CFG* (list item)))
    )
  )
)

(if (null *PL:CFG*) (PL:LoadConfigFromEnv))

;;; ----------------------------------------------------------------------------
;;; 2. QUAN LY LAYER & TIEN ICH HE THONG
;;; ----------------------------------------------------------------------------
(defun PL:EnsureLayer (doc name color / layers lyr)
  (setq layers (vla-get-Layers doc))
  (if (vl-catch-all-error-p (vl-catch-all-apply 'vla-Item (list layers name)))
    (progn
      (setq lyr (vla-Add layers name))
      (if color (vla-put-Color lyr color))
    )
  )
  name
)

(defun PL:BeginSys (doc)
  (setq *PL:OLD_OSMODE*  (getvar "OSMODE"))
  (setq *PL:OLD_CMDECHO* (getvar "CMDECHO"))
  (setq *PL:OLD_PEDIT*   (getvar "PEDITACCEPT"))
  (setq *PL:OLD_CLAYER*  (getvar "CLAYER"))
  (setvar "OSMODE" 0)
  (setvar "CMDECHO" 0)
  (setvar "PEDITACCEPT" 1)
  (vla-StartUndoMark doc)
)

(defun PL:EndSys (doc)
  (if *PL:OLD_OSMODE*  (setvar "OSMODE" *PL:OLD_OSMODE*))
  (if *PL:OLD_CMDECHO* (setvar "CMDECHO" *PL:OLD_CMDECHO*))
  (if *PL:OLD_PEDIT*   (setvar "PEDITACCEPT" *PL:OLD_PEDIT*))
  (if *PL:OLD_CLAYER*  (setvar "CLAYER" *PL:OLD_CLAYER*))
  (vl-catch-all-apply 'vla-EndUndoMark (list doc))
)

;;; ----------------------------------------------------------------------------
;;; 3. DCL DIALOG (HO TRO TIM FILE HOAC TAO TAM TU DONG)
;;; ----------------------------------------------------------------------------
(defun PL:WriteFallbackDCL (path / lines f ln)
  ;; Noi dung sinh tu PhanLop.dcl (chi dung khi khong tim thay file .dcl)
  (setq lines
    '(
          "phanlop_dlg : dialog {"
          "    label = \"PH\U+00C2N L\U+1EDAP \U+0110\U+1EA4T \U+0110\U+1EAEP CHUY\U+00CAN NGHI\U+1EC6P (K95 / K98) - v2.8.4\";"
          "    spacer;"
          "    : row {"
          "        : boxed_column {"
          "            label = \"1. Th\U+00F4ng s\U+1ED1 ph\U+00E2n l\U+1EDBp\";"
          "            width = 38;"
          "            : popup_list {"
          "                key = \"mcn_type\";"
          "                label = \"MCN \U+0111i\U+1EC3n h\U+00ECnh:\";"
          "                list = \"T\U+1EF1 \U+0111\U+1ED9ng theo Km (\U+0111\U+1ECDc text \U+0111\U+00E3 ch\U+1ECDn)\\nLo\U+1EA1i 1 (Hbv<=15cm)\\nLo\U+1EA1i 2 (Hbv 15~65cm)\\nLo\U+1EA1i 3 (n\U+1EC1n \U+0111\U+1EA5t y\U+1EBFu, c\U+00E1t K90)\\nLo\U+1EA1i 4 (Hbv>65cm)\\nLo\U+1EA1i 5 (b\U+1EA5t \U+0111\U+1ED1i x\U+1EE9ng)\\nSi\U+00EAu cao lo\U+1EA1i 1\\nSi\U+00EAu cao lo\U+1EA1i 2\\nKh\U+00F4ng \U+00E1p d\U+1EE5ng MCN (d\U+00F9ng th\U+00F4ng s\U+1ED1 h\U+1ED9p tho\U+1EA1i)\";"
          "                edit_width = 30;"
          "            }"
          "            : radio_row {"
          "                key = \"mode_k\";"
          "                label = \"Ch\U+1EBF \U+0111\U+1ED9 chia:\";"
          "                : radio_button {"
          "                    key = \"mode_uniform\";"
          "                    label = \"L\U+1EDBp \U+0111\U+1EC1u\";"
          "                }"
          "                : radio_button {"
          "                    key = \"mode_k98_k95\";"
          "                    label = \"K98 + K95\";"
          "                }"
          "            }"
          "            : edit_box {"
          "                key = \"h_k95\";"
          "                label = \"Chi\U+1EC1u d\U+00E0y l\U+1EDBp th\U+01B0\U+1EDDng / K95 (m):\";"
          "                edit_width = 10;"
          "            }"
          "            : edit_box {"
          "                key = \"total_k98\";"
          "                label = \"T\U+1ED5ng chi\U+1EC1u d\U+00E0y khu K98 \U+0111\U+1EC9nh (m):\";"
          "                edit_width = 10;"
          "            }"
          "            : edit_box {"
          "                key = \"h_k98\";"
          "                label = \"Chi\U+1EC1u d\U+00E0y m\U+1ED7i l\U+1EDBp K98 (m):\";"
          "                edit_width = 10;"
          "            }"
          "            spacer_0;"
          "            : popup_list {"
          "                key = \"dir_mode\";"
          "                label = \"H\U+01B0\U+1EDBng chia:\";"
          "                list = \"T\U+1EEB d\U+01B0\U+1EDBi l\U+00EAn (Bottom-Up)\\nT\U+1EEB tr\U+00EAn xu\U+1ED1ng (Top-Down)\";"
          "                edit_width = 24;"
          "            }"
          "            : popup_list {"
          "                key = \"rem_mode\";"
          "                label = \"X\U+1EED l\U+00FD l\U+1EDBp l\U+1EBB:\";"
          "                list = \"G\U+1ED9p v\U+00E0o l\U+1EDBp k\U+1EC1 n\U+1EBFu < Hmin\\nGi\U+1EEF nguy\U+00EAn t\U+1EA5t c\U+1EA3 l\U+1EDBp l\U+1EBB\\nChia \U+0111\U+1EC1u chi\U+1EC1u d\U+00E0y c\U+00E1c l\U+1EDBp\";"
          "                edit_width = 24;"
          "            }"
          "            : edit_box {"
          "                key = \"h_min\";"
          "                label = \"Chi\U+1EC1u d\U+00E0y t\U+1ED1i thi\U+1EC3u Hmin (m):\";"
          "                edit_width = 10;"
          "            }"
          "        }"
          "        : boxed_column {"
          "            label = \"2. \U+0110\U+01A1n v\U+1ECB, Ghi ch\U+00FA & Xu\U+1EA5t d\U+1EEF li\U+1EC7u\";"
          "            width = 40;"
          "            : row {"
          "                : popup_list {"
          "                    key = \"unit_mode\";"
          "                    label = \"\U+0110\U+01A1n v\U+1ECB v\U+1EBD:\";"
          "                    list = \"M\U+00E9t (1 unit = 1m)\\nMilim\U+00E9t (1000 unit = 1m)\\nCentim\U+00E9t (100 unit = 1m)\";"
          "                    edit_width = 18;"
          "                }"
          "                : edit_box {"
          "                    key = \"prec\";"
          "                    label = \"S\U+1ED1 l\U+1EBB:\";"
          "                    edit_width = 4;"
          "                }"
          "            }"
          "            : edit_box {"
          "                key = \"prefix\";"
          "                label = \"Ti\U+1EC1n t\U+1ED1 t\U+00EAn l\U+1EDBp:\";"
          "                edit_width = 14;"
          "            }"
          "            : edit_box {"
          "                key = \"txt_h\";"
          "                label = \"Chi\U+1EC1u cao ch\U+1EEF (theo \U+0111\U+01A1n v\U+1ECB v\U+1EBD):\";"
          "                edit_width = 10;"
          "            }"
          "            : popup_list {"
          "                key = \"label_fmt\";"
          "                label = \"Ki\U+1EC3u ghi ch\U+00FA:\";"
          "                list = \"T\U+00EAn l\U+1EDBp + Di\U+1EC7n t\U+00EDch (VD: L\U+1EDBp 1 - S=4.50m2)\\nCh\U+1EC9 t\U+00EAn l\U+1EDBp (VD: L\U+1EDBp 1)\\nT\U+00EAn + K + Di\U+1EC7n t\U+00EDch (VD: L1 [K95] S=4.50)\\nKh\U+00F4ng ghi ch\U+00FA\\nT\U+00EAn + Chi\U+1EC1u d\U+00E0y (VD: L\U+1EDBp 1 - d=0.25m)\\nT\U+00EAn + B\U+1EC1 r\U+1ED9ng (VD: L\U+1EDBp 1 - B=6.50m)\\nT\U+00EAn + Kho\U+1EA3ng c\U+00E1ch t\U+1EDBi tim (VD: L\U+1EDBp 1 - T 0.0~3.2 / P 0.0~3.3)\";"
          "                edit_width = 24;"
          "            }"
          "            : toggle {"
          "                key = \"num_per_k\";"
          "                label = \"\U+0110\U+00E1nh s\U+1ED1 l\U+1EDBp ri\U+00EAng theo t\U+1EEBng lo\U+1EA1i \U+0111\U+1ED9 ch\U+1EB7t\";"
          "            }"
          "            : toggle {"
          "                key = \"num_top_down\";"
          "                label = \"\U+0110\U+00E1nh s\U+1ED1 th\U+1EE9 t\U+1EF1 t\U+1EEB tr\U+00EAn xu\U+1ED1ng\";"
          "            }"
          "            spacer_0;"
          "            : row {"
          "                : toggle {"
          "                    key = \"draw_line\";"
          "                    label = \"V\U+1EBD \U+0111\U+01B0\U+1EDDng chia\";"
          "                }"
          "                : toggle {"
          "                    key = \"draw_bnd\";"
          "                    label = \"T\U+1EA1o Polyline l\U+1EDBp\";"
          "                }"
          "            }"
          "            : row {"
          "                : toggle {"
          "                    key = \"draw_hatch\";"
          "                    label = \"T\U+00F4 Hatch xen k\U+1EBD\";"
          "                }"
          "                : popup_list {"
          "                    key = \"hatch_pat\";"
          "                    label = \"M\U+1EABu:\";"
          "                    list = \"ANSI31\\nANSI37\\nSOLID\\nNET\";"
          "                    edit_width = 10;"
          "                }"
          "            }"
          "            : edit_box {"
          "                key = \"hatch_scl\";"
          "                label = \"T\U+1EF7 l\U+1EC7 Hatch:\";"
          "                edit_width = 10;"
          "            }"
          "            : row {"
          "                : toggle {"
          "                    key = \"out_table\";"
          "                    label = \"Ch\U+00E8n b\U+1EA3ng th\U+1ED1ng k\U+00EA CAD\";"
          "                }"
          "                : toggle {"
          "                    key = \"out_csv\";"
          "                    label = \"Xu\U+1EA5t file CSV/Excel\";"
          "                }"
          "            }"
          "            : popup_list {"
          "                key = \"out_side\";"
          "                label = \"Xu\U+1EA5t b\U+1EA3ng/CSV:\";"
          "                list = \"Xu\U+1EA5t c\U+1EA3 hai b\U+00EAn\\nCh\U+1EC9 b\U+00EAn Tr\U+00E1i\\nCh\U+1EC9 b\U+00EAn Ph\U+1EA3i\";"
          "                edit_width = 24;"
          "            }"
          "            : toggle {"
          "                key = \"list_empty\";"
          "                label = \"Li\U+1EC7t k\U+00EA c\U+1EA3 c\U+1ECDc kh\U+00F4ng c\U+00F3 l\U+1EDBp (b\U+1EA3ng + CSV)\";"
          "            }"
          "        }"
          "    }"
          "    spacer;"
          "    : boxed_radio_row {"
          "        label = \"3. Ph\U+01B0\U+01A1ng th\U+1EE9c ch\U+1ECDn v\U+00F9ng ph\U+00E2n l\U+1EDBp\";"
          "        : radio_button {"
          "            key = \"sel_pline\";"
          "            label = \"Ch\U+1ECDn Polyline k\U+00EDn (h\U+1ED7 tr\U+1EE3 nhi\U+1EC1u v\U+00F9ng)\";"
          "        }"
          "        : radio_button {"
          "            key = \"sel_pick\";"
          "            label = \"Pick \U+0111i\U+1EC3m b\U+00EAn trong v\U+00F9ng (Boundary)\";"
          "        }"
          "        : radio_button {"
          "            key = \"sel_hatch\";"
          "            label = \"Ch\U+1ECDn Hatch c\U+00F3 s\U+1EB5n (nhanh, khuy\U+00EAn d\U+00F9ng cho MCN)\";"
          "        }"
          "    }"
          "    spacer;"
          "    : row {"
          "        fixed_width = true;"
          "        alignment = centered;"
          "        : button {"
          "            key = \"accept\";"
          "            label = \"  TH\U+1EF0C HI\U+1EC6N (OK)  \";"
          "            is_default = true;"
          "            width = 20;"
          "        }"
          "        : button {"
          "            key = \"reset_def\";"
          "            label = \"M\U+1EB7c \U+0111\U+1ECBnh\";"
          "            width = 14;"
          "        }"
          "        : button {"
          "            key = \"cancel\";"
          "            label = \"H\U+1EE7y b\U+1ECF\";"
          "            is_cancel = true;"
          "            width = 14;"
          "        }"
          "    }"
          "}"
     ))
  (if (not (PL:WriteUtf8 path lines))
    (if (setq f (open path "w"))
      (progn (foreach ln lines (write-line ln f)) (close f))
    )
  )
)

(defun PL:SyncDialogTiles ()
  (if (= (PL:GetCfg "mode_k") 0)
    (progn
      (set_tile "mode_uniform" "1")
      (set_tile "mode_k98_k95" "0")
      (mode_tile "total_k98" 1)
      (mode_tile "h_k98" 1)
    )
    (progn
      (set_tile "mode_uniform" "0")
      (set_tile "mode_k98_k95" "1")
      (mode_tile "total_k98" 0)
      (mode_tile "h_k98" 0)
    )
  )
  (set_tile "mcn_type"     (itoa (PL:GetCfg "mcn_type")))
  (set_tile "h_k95"        (rtos (PL:GetCfg "h_k95") 2 4))
  (set_tile "total_k98"    (rtos (PL:GetCfg "total_k98") 2 4))
  (set_tile "h_k98"        (rtos (PL:GetCfg "h_k98") 2 4))
  (set_tile "dir_mode"     (itoa (PL:GetCfg "dir_mode")))
  (set_tile "rem_mode"     (itoa (PL:GetCfg "rem_mode")))
  (set_tile "h_min"        (rtos (PL:GetCfg "h_min") 2 4))
  (mode_tile "h_min" (if (= (PL:GetCfg "rem_mode") 0) 0 1))

  (set_tile "unit_mode"    (itoa (PL:GetCfg "unit_mode")))
  (set_tile "prec"         (itoa (PL:GetCfg "prec")))
  (set_tile "prefix"       (PL:GetCfg "prefix"))
  (set_tile "txt_h"        (rtos (PL:GetCfg "txt_h") 2 4))
  (set_tile "label_fmt"    (itoa (PL:GetCfg "label_fmt")))
  (set_tile "num_per_k" (itoa (PL:GetCfg "num_per_k")))
  (set_tile "num_top_down" (itoa (PL:GetCfg "num_top_down")))
  (set_tile "draw_line"    (itoa (PL:GetCfg "draw_line")))
  (set_tile "draw_bnd"     (itoa (PL:GetCfg "draw_bnd")))
  (set_tile "draw_hatch"   (itoa (PL:GetCfg "draw_hatch")))
  (set_tile "hatch_pat"    (itoa (PL:GetCfg "hatch_pat")))
  (set_tile "hatch_scl"    (rtos (PL:GetCfg "hatch_scl") 2 4))
  ;; 2.5.9: chi ke duong chia lop -> khoa cac tuy chon vung kin/hatch
  (set_tile "draw_bnd" "0")
  (set_tile "draw_hatch" "0")
  (foreach k '("draw_bnd" "draw_hatch" "hatch_pat" "hatch_scl") (mode_tile k 1))

  (set_tile "out_table"    (itoa (PL:GetCfg "out_table")))
  (set_tile "out_csv"      (itoa (PL:GetCfg "out_csv")))
  (set_tile "out_side"     (itoa (PL:GetCfg "out_side")))
  (set_tile "list_empty"   (itoa (PL:GetCfg "list_empty")))
  (set_tile "sel_pline" (if (= (PL:GetCfg "sel_mode") 0) "1" "0"))
  (set_tile "sel_pick"  (if (= (PL:GetCfg "sel_mode") 1) "1" "0"))
  (set_tile "sel_hatch" (if (= (PL:GetCfg "sel_mode") 2) "1" "0"))
)

(defun PL:ReadDialogTiles (/ hk95 tk98 hk98 hmin txth hscl prec)
  (PL:SetCfg "mode_k" (if (= (get_tile "mode_k98_k95") "1") 1 0))
  (setq hk95 (atof (get_tile "h_k95")))
  (setq tk98 (atof (get_tile "total_k98")))
  (setq hk98 (atof (get_tile "h_k98")))
  (setq hmin (atof (get_tile "h_min")))
  (setq txth (atof (get_tile "txt_h")))
  (setq hscl (atof (get_tile "hatch_scl")))
  (setq prec (atoi (get_tile "prec")))

  (if (<= hk95 0.0) (setq hk95 0.25))
  (if (< tk98 0.0)  (setq tk98 0.50))
  (if (<= hk98 0.0) (setq hk98 0.25))
  (if (< hmin 0.0)  (setq hmin 0.0))
  (if (<= txth 0.0) (setq txth 0.20))
  (if (<= hscl 0.0) (setq hscl 1.0))
  (if (< prec 0)    (setq prec 0))
  (if (> prec 6)    (setq prec 6))

  (PL:SetCfg "mcn_type"     (atoi (get_tile "mcn_type")))
  (PL:SetCfg "h_k95"        hk95)
  (PL:SetCfg "total_k98"    tk98)
  (PL:SetCfg "h_k98"        hk98)
  (PL:SetCfg "dir_mode"     (atoi (get_tile "dir_mode")))
  (PL:SetCfg "rem_mode"     (atoi (get_tile "rem_mode")))
  (PL:SetCfg "h_min"        hmin)
  (PL:SetCfg "unit_mode"    (atoi (get_tile "unit_mode")))
  (PL:SetCfg "prec"         prec)
  (PL:SetCfg "prefix"       (get_tile "prefix"))
  (PL:SetCfg "txt_h"        txth)
  (PL:SetCfg "label_fmt"    (atoi (get_tile "label_fmt")))
  (PL:SetCfg "num_per_k" (atoi (get_tile "num_per_k")))
  (PL:SetCfg "num_top_down" (atoi (get_tile "num_top_down")))
  (PL:SetCfg "draw_line"    (atoi (get_tile "draw_line")))
  (PL:SetCfg "draw_bnd"     0)
  (PL:SetCfg "draw_hatch"   0)
  (PL:SetCfg "hatch_pat"    (atoi (get_tile "hatch_pat")))
  (PL:SetCfg "hatch_scl"    hscl)
  (PL:SetCfg "out_table"    (atoi (get_tile "out_table")))
  (PL:SetCfg "out_csv"      (atoi (get_tile "out_csv")))
  (PL:SetCfg "out_side"     (atoi (get_tile "out_side")))
  (PL:SetCfg "list_empty"   (atoi (get_tile "list_empty")))
  (PL:SetCfg "sel_mode"     (cond ((= (get_tile "sel_hatch") "1") 2)
                                  ((= (get_tile "sel_pick") "1") 1)
                                  (T 0)))
)

(defun PL:ShowDialog (/ dclPath dclId res)
  (setq dclPath (findfile "PhanLop.dcl"))
  (if (null dclPath)
    (progn
      (setq dclPath (strcat (getvar "TEMPPREFIX") "PhanLop_auto.dcl"))
      (PL:WriteFallbackDCL dclPath)
    )
  )
  (setq dclId (load_dialog dclPath))
  (if (not (new_dialog "phanlop_dlg" dclId))
    (progn
      (unload_dialog dclId)
      (alert "Kh\U+00F4ng th\U+1EC3 m\U+1EDF h\U+1ED9p tho\U+1EA1i PhanLop.dcl!")
      nil
    )
    (progn
      (PL:SyncDialogTiles)

      (action_tile "mcn_type"     "(PL:OnMcnTile)")
      (action_tile "mode_uniform" "(mode_tile \"total_k98\" 1)(mode_tile \"h_k98\" 1)")
      (action_tile "mode_k98_k95" "(mode_tile \"total_k98\" 0)(mode_tile \"h_k98\" 0)")
      (action_tile "rem_mode"     "(mode_tile \"h_min\" (if (= $value \"0\") 0 1))")
      (action_tile "reset_def"    "(setq *PL:CFG* (PL:DefaultConfig))(PL:SyncDialogTiles)")
      (action_tile "accept"       "(PL:ReadDialogTiles)(PL:SaveConfigToEnv)(done_dialog 1)")
      (action_tile "cancel"       "(done_dialog 0)")

      (setq res (start_dialog))
      (unload_dialog dclId)
      (= res 1)
    )
  )
)

;;; ----------------------------------------------------------------------------
;;; 4. TINH TOAN KHOANG CHIA LOP (INTERVALS)
;;; ----------------------------------------------------------------------------
(defun PL:SliceZone (zBot zTop hStep dirMode remMode hMin kLabel / dz n step y nextY lst i)
  (setq dz (- zTop zBot))
  (if (> dz 1e-6)
    (cond
      ;; Chia deu
      ((= remMode 2)
        (setq n (fix (/ dz hStep)))
        (if (> (- dz (* n hStep)) 1e-6) (setq n (1+ n)))
        (if (< n 1) (setq n 1))
        (setq step (/ dz (float n)))
        (setq i 0)
        (while (< i n)
          (setq y (+ zBot (* i step)))
          (setq nextY (if (= i (1- n)) zTop (+ zBot (* (1+ i) step))))
          (setq lst (append lst (list (list y nextY kLabel))))
          (setq i (1+ i))
        )
      )
      ;; Tu duoi len
      ((= dirMode 0)
        (setq y zBot)
        (while (< (+ y hStep) (- zTop 1e-6))
          (setq lst (append lst (list (list y (+ y hStep) kLabel))))
          (setq y (+ y hStep))
        )
        (if (and (= remMode 0) (< (- zTop y) hMin) lst)
          ;; Gop lop du vao lop ke cuoi
          (setq lst
            (append
              (reverse (cdr (reverse lst)))
              (list (list (car (last lst)) zTop kLabel))
            )
          )
          (if (> (- zTop y) 1e-6)
            (setq lst (append lst (list (list y zTop kLabel))))
          )
        )
      )
      ;; Tu tren xuong
      (T
        (setq y zTop)
        (while (> (- y hStep) (+ zBot 1e-6))
          (setq lst (cons (list (- y hStep) y kLabel) lst))
          (setq y (- y hStep))
        )
        (if (and (= remMode 0) (< (- y zBot) hMin) lst)
          ;; Gop lop du vao lop ke thap nhat
          (setq lst
            (cons
              (list zBot (cadr (car lst)) kLabel)
              (cdr lst)
            )
          )
          (if (> (- y zBot) 1e-6)
            (setq lst (cons (list zBot y kLabel) lst))
          )
        )
      )
    )
  )
  lst
)

;;; Chuoi khoang cach tu tim: "T 0.0~3.2 / P 0.0~3.3" tu cac dong sideRows (dien tich ben d1 d2 rong)
(defun PL:JoinSides (rows prec / out r s)
  (foreach r rows
    (setq out
      (append out
        (list (strcat (if (= (car (vl-string->list (cadr r))) 84) "T" "P")
                      " " (rtos (nth 2 r) 2 prec) "~" (rtos (nth 3 r) 2 prec))))))
  (if out
    (progn
      (setq r (car out))
      (foreach s (cdr out) (setq r (strcat r " / " s)))
      r)
    "-")
)

(defun PL:BuildIntervals0 (minY maxY unitScale / modeK hk95 tk98 hk98 hmin dirMode remMode ySplit res)
  (setq modeK   (PL:GetCfg "mode_k"))
  (setq hk95    (* (PL:GetCfg "h_k95") unitScale))
  (setq tk98    (* (PL:GetCfg "total_k98") unitScale))
  (setq hk98    (* (PL:GetCfg "h_k98") unitScale))
  (setq hmin    (* (PL:GetCfg "h_min") unitScale))
  (setq dirMode (PL:GetCfg "dir_mode"))
  (setq remMode (PL:GetCfg "rem_mode"))

  (if (or (= modeK 0) (<= tk98 1e-6))
    (setq res (PL:SliceZone minY maxY hk95 dirMode remMode hmin (if (= modeK 0) "" "K95")))
    (progn
      (setq ySplit (- maxY tk98))
      (if (<= ySplit (+ minY 1e-6))
        (setq res (PL:SliceZone minY maxY hk98 dirMode remMode hmin "K98"))
        (setq res
          (append
            (PL:SliceZone minY ySplit hk95 dirMode remMode hmin "K95")
            (PL:SliceZone ySplit maxY hk98 dirMode remMode hmin "K98")
          )
        )
      )
    )
  )
  res
)

(defun PL:BuildIntervals (minY maxY unitScale env)
  ;; Vung cat (hatch khop dong "S. Dap bu dao dat yeu"): chia toan bo K90 LUON tu duoi len (dirMode 0, bat ke cau hinh dat dap); vung khac: chia binh thuong
  (if *PL:CURSAND*
    (PL:SliceZone minY maxY (* (PL:GetCfg "h_k95") unitScale) 0 (PL:GetCfg "rem_mode") (* (PL:GetCfg "h_min") unitScale) "K90")
    (PL:BuildIntervals0 minY maxY unitScale)
  )
)

;;; ----------------------------------------------------------------------------
;;; 5. HINH HOC REGION, CAT LOP, TIM TAM & VE DOI TUONG
;;; ----------------------------------------------------------------------------
(defun PL:MakeRectRegion (ms x1 y1 x2 y2 / pts arr pl regArr reg)
  (setq pts (list x1 y1 x2 y1 x2 y2 x1 y2))
  (setq arr (vlax-make-safearray vlax-vbDouble (cons 0 7)))
  (vlax-safearray-fill arr pts)
  (setq pl (vla-AddLightWeightPolyline ms arr))
  (vla-put-Closed pl :vlax-true)
  (setq regArr (vlax-invoke ms 'AddRegion (list pl)))
  (vla-Delete pl)
  (if regArr (car regArr) nil)
)

;;; ----------------------------------------------------------------------------
;;; 6. XU LY MOT POLYLINE KIN
;;; ----------------------------------------------------------------------------
(setq *PL:CX* nil)
(setq *PL:SEC* nil *PL:SECS* nil *PL:DIMS* nil)
(setq *PL:MSS* nil) ; (y-mat-so-sanh cao-do-mat-so-sanh) cua mat cat dang xu ly

(defun PL:US ()
  ;; he so don vi ve -> met (cac khoang cach khung ban ve tinh theo met)
  (cond ((= (PL:GetCfg "unit_mode") 1) 1000.0) ((= (PL:GetCfg "unit_mode") 2) 100.0) (T 1.0))
)


(defun PL:LoadDims (pat / ss i d p q r ys res)
  ;; Doc moi dim co layer khop pat (vd PNT-FILL*) trong Model Space: ((xa xb ymin ymax) ...). Dung "_X" de khong sot dim ngoai man hinh
  (setq i 0 ss (ssget "_X" (list '(0 . "DIMENSION") (cons 8 pat) '(410 . "Model"))))
  (while (and ss (< i (sslength ss)))
    (setq d (entget (ssname ss i)) p (cdr (assoc 13 d)) q (cdr (assoc 14 d)) r (cdr (assoc 10 d)))
    (if (and p q (> (abs (- (car p) (car q))) 1e-4))
      (setq ys  (mapcar 'cadr (if r (list p q r) (list p q)))
            res (cons (list (min (car p) (car q)) (max (car p) (car q)) (apply 'min ys) (apply 'max ys)) res)))
    (setq i (1+ i))
  )
  res
)

(defun PL:PntIntervals (kx ky)
  ;; Vung dap = dim PNT-FILL*. Dim CUT / XLMDC khong phai vung dap nen khong tinh
  (PL:DimIntervals kx ky "PNT-FILL*")
)

(defun PL:DimIntervals (kx ky pat / us c lst res cur)
  ;; Hop cac khoang X cua dim layer pat cua RIENG mat cat nay, da sap xep va gop chong lan; nil = mat cat khong co dim do.
  ;; *PL:DIMS* la bo nho dem ((pat . ds-dim) ...) cua mot lan chay
  (if (null (setq c (assoc pat *PL:DIMS*)))
    (setq c (cons pat (PL:LoadDims pat)) *PL:DIMS* (cons c *PL:DIMS*)))
  (setq us (PL:US))
  (foreach v (cdr c)
    (if (and (<= (car v) (+ kx (* 42.0 us))) (>= (cadr v) (- kx (* 42.0 us)))
             (<= (nth 2 v) (+ ky (* 3.0 us))) (>= (nth 3 v) (- ky (* 7.5 us)))) ; mat cat xep chong cach ~15 m: chi tim nua khoang cach
      (setq lst (cons (list (car v) (cadr v)) lst))))
  (if lst
    (progn
      (setq lst (vl-sort lst '(lambda (a b) (< (car a) (car b)))))
      (setq cur (car lst))
      (foreach iv (cdr lst)
        (if (<= (car iv) (+ (cadr cur) 0.01))
          (setq cur (list (car cur) (max (cadr cur) (cadr iv))))
          (setq res (append res (list cur)) cur iv)
        )
      )
      (append res (list cur))
    )
    nil
  )
)

(defun PL:ClipPtsToSpans (plPts spans / res l p q xa ya xb yb iv a b dx t0)
  ;; Lay cac dinh plPts nam trong spans + giao diem bien tai mep spans
  (if (null spans)
    plPts
    (progn
      (setq l plPts)
      (while l
        (setq p (car l) q (if (cdr l) (cadr l) (car plPts)))
        (setq xa (car p) ya (cadr p) xb (car q) yb (cadr q))
        (foreach iv spans
          (setq a (car iv) b (cadr iv))
          (if (and (>= xa (- a 1e-6)) (<= xa (+ b 1e-6)))
            (setq res (cons p res)))
          (setq dx (- xb xa))
          (if (> (abs dx) 1e-9)
            (progn
              (setq t0 (/ (- a xa) dx))
              (if (and (> t0 1e-6) (< t0 (- 1.0 1e-6)))
                (setq res (cons (list a (+ ya (* t0 (- yb ya)))) res)))
              (setq t0 (/ (- b xa) dx))
              (if (and (> t0 1e-6) (< t0 (- 1.0 1e-6)))
                (setq res (cons (list b (+ ya (* t0 (- yb ya)))) res)))
            )
          )
        )
        (setq l (cdr l))
      )
      (if res res plPts)
    )
  )
)

(defun PL:ClipPairsToSpans (xs spans / i xA xB iv cA cB out)
  ;; Cat cac cap doan [xA, xB] theo danh sach khoang spans
  (if (null spans)
    xs
    (progn
      (setq i 0)
      (while (< (1+ i) (length xs))
        (setq xA (nth i xs) xB (nth (1+ i) xs))
        (foreach iv spans
          (setq cA (max xA (car iv)) cB (min xB (cadr iv)))
          (if (> (- cB cA) 1e-6)
            (setq out (append out (list cA cB)))
          )
        )
        (setq i (+ i 2))
      )
      out
    )
  )
)

(defun PL:EnvSegs (x1 x2 yLo yHi / ss i d et pts p segs q xa ya xb yb tmp m)
  ;; cac doan BK-CORIDOR (khong dung) trong dai X [x1,x2]: list (xa ya xb yb), xa<xb, da cat theo dai
  (setq ss (ssget "_C" (list (- x1 0.3) yLo) (list (+ x2 0.3) yHi) '((8 . "BK-CORIDOR"))))
  (setq i 0)
  (while (and ss (< i (sslength ss)))
    (setq d (entget (ssname ss i)) et (cdr (assoc 0 d)) pts nil)
    (cond
      ((= et "LINE") (setq pts (list (cdr (assoc 10 d)) (cdr (assoc 11 d)))))
      ((= et "LWPOLYLINE")
       (foreach q d (if (= (car q) 10) (setq pts (append pts (list (cdr q)))))))
    )
    (setq p pts)
    (while (and p (cdr p))
      (setq xa (car (car p)) ya (cadr (car p)) xb (car (cadr p)) yb (cadr (cadr p)))
      (if (> xa xb)
        (setq tmp xa xa xb xb tmp tmp ya ya yb yb tmp))
      (if (and (> (- xb xa) 1e-6) (< xa x2) (> xb x1))
        (progn
          (setq m (/ (- yb ya) (- xb xa)))
          (if (< xa x1) (setq ya (+ ya (* m (- x1 xa))) xa x1))
          (if (> xb x2) (setq yb (+ ya (* m (- x2 xa))) xb x2))
          (if (and (>= ya yLo) (>= yb yLo))
            (setq segs (cons (list xa ya xb yb) segs)))))
      (setq p (cdr p))
    )
    (setq i (1+ i))
  )
  segs
)

(defun PL:CoridorEnv (x1 x2 yLo yHi)
  ;; bien duoi cung cua BK-CORIDOR trong [x1,x2]: list (x y) tang dan theo x
  (PL:EnvSweep (PL:EnvSegs x1 x2 yLo yHi) nil)
)

(defun PL:EnvPolyline (ms env / n arr i pt)
  ;; polyline 2D tu bien env (can >=2 diem)
  (if (>= (length env) 2)
    (progn
      (setq n (length env) arr (vlax-make-safearray vlax-vbdouble (cons 0 (1- (* 2 n)))) i 0)
      (foreach pt env
        (vlax-safearray-put-element arr i (car pt))
        (vlax-safearray-put-element arr (1+ i) (cadr pt))
        (setq i (+ i 2)))
      (vla-AddLightWeightPolyline ms arr))
  )
)

(defun PL:EnvAtX (env x / n i p q dx)
  ;; Noi suy (hoac ngoai suy) cao do Y cua bien env tai toa do X
  (setq n (length env))
  (cond
    ((<= x (car (car env)))
     (setq p (car env) q (cadr env) dx (- (car q) (car p)))
     (if (> (abs dx) 1e-9)
       (+ (cadr p) (* (/ (- (cadr q) (cadr p)) dx) (- x (car p))))
       (cadr p)))
    ((>= x (car (last env)))
     (setq p (nth (- n 2) env) q (last env) dx (- (car q) (car p)))
     (if (> (abs dx) 1e-9)
       (+ (cadr q) (* (/ (- (cadr q) (cadr p)) dx) (- x (car q))))
       (cadr q)))
    (T
     (setq i 0)
     (while (and (< (1+ i) n) (< (car (nth (1+ i) env)) x))
       (setq i (1+ i)))
     (setq p (nth i env) q (nth (1+ i) env) dx (- (car q) (car p)))
     (if (> (abs dx) 1e-9)
       (+ (cadr p) (* (/ (- (cadr q) (cadr p)) dx) (- x (car p))))
       (cadr p)))
  )
)

(defun PL:ExtendEnv (env x1 x2 / res p)
  ;; Mo rong bien env phu het dai [x1, x2]
  (setq res (list (list x1 (PL:EnvAtX env x1))))
  (foreach p env
    (if (and (> (car p) (+ x1 1e-5)) (< (car p) (- x2 1e-5)))
      (setq res (append res (list p)))))
  (append res (list (list x2 (PL:EnvAtX env x2))))
)

(defun PL:ShiftEnv (env d / )
  (mapcar '(lambda (p) (list (car p) (- (cadr p) d))) env)
)

(defun PL:PlinePts (plObj / cl pts stp)
  ;; LWPOLYLINE: cap (x y); POLYLINE 2D/3D: bo ba (x y z). Cung (bulge) duoc coi la doan thang.
  (setq stp (if (= (vla-get-ObjectName plObj) "AcDbPolyline") 2 3))
  (setq cl (vlax-safearray->list (vlax-variant-value (vla-get-Coordinates plObj))))
  (while cl
    (setq pts (cons (list (car cl) (cadr cl)) pts))
    (setq cl (if (= stp 2) (cddr cl) (cdddr cl))))
  (reverse pts)
)

;;; Y cua bien env tai nhieu X cung luc: pts da sap xep tang theo X (list (x y ...)).
;;; Tra list (envY - y) cua tung diem, cung thu tu pts. Quet 1 luot O(n+m), cung cong thuc PL:EnvAtX.
(defun PL:EnvDepths (env pts / rest n x p q dx ey res xl pt)
  (setq n (length env) rest env xl (car (last env)))
  (foreach pt pts
    (setq x (car pt))
    (while (and (cdr rest) (cdr (cdr rest)) (< (car (cadr rest)) x))
      (setq rest (cdr rest)))
    (cond
      ((<= x (car (car env)))
       (setq p (car env) q (cadr env) dx (- (car q) (car p)))
       (setq ey (if (> (abs dx) 1e-9) (+ (cadr p) (* (/ (- (cadr q) (cadr p)) dx) (- x (car p)))) (cadr p))))
      ((>= x xl)
       (setq q (last env) p (nth (- n 2) env) dx (- (car q) (car p)))
       (setq ey (if (> (abs dx) 1e-9) (+ (cadr q) (* (/ (- (cadr q) (cadr p)) dx) (- x (car q)))) (cadr q))))
      (T
       (setq p (car rest) q (cadr rest) dx (- (car q) (car p)))
       (setq ey (if (> (abs dx) 1e-9) (+ (cadr p) (* (/ (- (cadr q) (cadr p)) dx) (- x (car p)))) (cadr p))))
    )
    (setq res (cons (- ey (cadr pt)) res))
  )
  (reverse res)
)

(defun PL:AlignEnvAndDepths (env plPts minX maxX minY maxY / d0 d maxD p sp ds)
  ;; Can bien env tiep xuc dinh cao nhat cua vung dap va tinh chieu sau lon nhat theo phuong Y
  (if (>= (length env) 2)
    (progn
      ;; min / max cua do sau khong phu thuoc thu tu diem -> sap theo X de quet 1 luot
      (setq sp (vl-sort plPts '(lambda (a b) (< (car a) (car b)))))
      (setq d0 nil)
      (foreach d (PL:EnvDepths env sp)
        (if (or (null d0) (< d d0)) (setq d0 d))
      )
      (if d0 (setq env (PL:ShiftEnv env d0)))
      (setq env (PL:ExtendEnv env (- minX 10.0) (+ maxX 10.0)))
      (setq maxD 0.0)
      (foreach d (PL:EnvDepths env sp)
        (if (> d maxD) (setq maxD d))
      )
      (list env maxD T)
    )
    (list (list (list (- minX 10.0) maxY) (list (+ maxX 10.0) maxY)) (- maxY minY) nil)
  )
)

(defun PL:MakeSlopedStripRegion (ms env dTop dBot / ptsTop ptsBot polyPts arr i pt pl regArr)
  ;; Tao Region dai nghieng giua do sau dTop va dBot tinh tu bien env
  (setq ptsTop (PL:ShiftEnv env dTop)
        ptsBot (reverse (PL:ShiftEnv env dBot))
        polyPts (append ptsTop ptsBot)
        arr (vlax-make-safearray vlax-vbDouble (cons 0 (1- (* 2 (length polyPts)))))
        i 0)
  (foreach pt polyPts
    (vlax-safearray-put-element arr i (car pt))
    (vlax-safearray-put-element arr (1+ i) (cadr pt))
    (setq i (+ i 2))
  )
  (setq pl (vla-AddLightWeightPolyline ms arr))
  (vla-put-Closed pl :vlax-true)
  (setq regArr (vl-catch-all-apply 'vlax-invoke (list ms 'AddRegion (list pl))))
  (vla-Delete pl)
  (if (and (not (vl-catch-all-error-p regArr)) regArr) (car regArr) nil)
)

(defun PL:IntersectEnvWithPline (ms plObj env d / pts cutPl r iv xs dedup x)
  ;; Giao duong env dich xuong do sau d voi plObj, tra ve danh sach X tang dan da loai trung
  (setq pts (PL:ShiftEnv env d)
        cutPl (PL:EnvPolyline ms pts))
  (if cutPl
    (progn
      (setq r (vl-catch-all-apply 'vla-IntersectWith (list cutPl plObj 0)))
      (vla-Delete cutPl)
      (if (not (vl-catch-all-error-p r))
        (progn
          (setq iv (vl-catch-all-apply 'vlax-safearray->list (list (vlax-variant-value r))))
          (if (not (vl-catch-all-error-p iv))
            (while (>= (length iv) 3)
              (setq xs (cons (car iv) xs) iv (cdddr iv))))))
      (setq xs (vl-sort xs '<))
      (foreach x xs
        (if (or (null dedup) (> (abs (- x (car dedup))) 1e-5))
          (setq dedup (cons x dedup))))
      (reverse dedup)
    )
    nil
  )
)

(defun PL:DrawSlopedCutLines (ms plObj env d lyrName pntInts / pts xs i xA xB segPts p segPl)
  ;; Ve cac doan duong chia lop theo bien env tai do sau d, cat dung theo bien plObj va dim PNT
  (setq xs (PL:IntersectEnvWithPline ms plObj env d))
  (if (or (null xs) (/= (rem (length xs) 2) 0))
    (setq xs (PL:IntersectEnvWithPline ms plObj env (+ d 1e-4)))
  )
  (setq xs (PL:ClipPairsToSpans xs pntInts))
  (setq pts (PL:ShiftEnv env d) i 0)
  (while (< (1+ i) (length xs))
    (setq xA (nth i xs) xB (nth (1+ i) xs))
    (if (> (- xB xA) 1e-6)
      (progn
        (setq segPts (list (list xA (PL:EnvAtX pts xA))))
        (foreach p pts
          (if (and (> (car p) (+ xA 1e-6)) (< (car p) (- xB 1e-6)))
            (setq segPts (append segPts (list p)))))
        (setq segPts (append segPts (list (list xB (PL:EnvAtX pts xB)))))
        (setq segPl (PL:EnvPolyline ms segPts))
        (if segPl (vla-put-Layer segPl lyrName))
      )
    )
    (setq i (+ i 2))
  )
)

(defun PL:FindWidestMidPt (ms plObj env dMid pntInts / xs i bestW bestX w)
  ;; Tim diem giua doan rong nhat doc theo duong giua lop tai do sau dMid (trong pham vi dim PNT)
  (setq xs (PL:IntersectEnvWithPline ms plObj env dMid))
  (if (or (null xs) (/= (rem (length xs) 2) 0))
    (setq xs (PL:IntersectEnvWithPline ms plObj env (+ dMid 1e-4)))
  )
  (setq xs (PL:ClipPairsToSpans xs pntInts))
  (setq bestW -1.0 bestX nil i 0)
  (while (< (1+ i) (length xs))
    (setq w (- (nth (1+ i) xs) (nth i xs)))
    (if (> w bestW)
      (setq bestW w bestX (* 0.5 (+ (nth i xs) (nth (1+ i) xs)))))
    (setq i (+ i 2))
  )
  (if bestX
    (list bestX (- (PL:EnvAtX env bestX) dMid))
    nil
  )
)

(defun PL:SideInfo (reg sg half / cpy hc ar mn mx res ok cx bb fast)
  ;; Tra ve (dien_tich_tho x1 x2) cua phan Region o ben sg (-1 trai, 1 phai, 0 ca hai)
  ;; half: Region nua mat phang da dung san (1 lan / vung), chi Copy ra de giao
  ;; Nhanh: lop nam tron mot ben tim (theo bbox) -> khong can Copy/Boolean (tiet kiem phan lon thoi gian ACIS)
  (setq cx *PL:CX* fast nil)
  (if (and (/= sg 0) half cx)
    (progn
      (setq bb (vl-catch-all-apply 'vla-GetBoundingBox (list reg 'mn 'mx)))
      (if (not (vl-catch-all-error-p bb))
        (progn
          (setq mn (vlax-safearray->list mn) mx (vlax-safearray->list mx))
          (cond
            ((if (< sg 0) (<= (car mx) (- cx 1e-4)) (>= (car mn) (+ cx 1e-4)))
             ;; tron ben sg
             (setq ar (vl-catch-all-apply 'vla-get-Area (list reg)) fast T)
             (if (and (not (vl-catch-all-error-p ar)) (> ar 1e-6))
               (setq res (list ar (car mn) (car mx)))))
            ((if (< sg 0) (>= (car mn) (+ cx 1e-4)) (<= (car mx) (- cx 1e-4)))
             ;; tron ben doi dien -> rong
             (setq fast T res nil))
          )
        )
      )
    )
  )
  (if fast
    res
  (progn
  (setq cpy (vl-catch-all-apply 'vla-Copy (list reg)) ok T)
  (if (vl-catch-all-error-p cpy)
    nil
    (progn
      (if (/= sg 0)
        (if half
          (progn
            (setq hc (vl-catch-all-apply 'vla-Copy (list half)))
            (if (vl-catch-all-error-p hc)
              (setq ok nil)
              (progn
                (if (vl-catch-all-error-p (vl-catch-all-apply 'vla-Boolean (list cpy acIntersection hc)))
                  (setq ok nil))
                (if (not (vlax-erased-p hc)) (vl-catch-all-apply 'vla-Delete (list hc)))
              )
            )
          )
          (setq ok nil)
        )
      )
      (if ok
        (progn
          (setq ar (vl-catch-all-apply 'vla-get-Area (list cpy)))
          (if (and (not (vl-catch-all-error-p ar)) (> ar 1e-6))
            (progn
              (vla-GetBoundingBox cpy 'mn 'mx)
              (setq mn (vlax-safearray->list mn) mx (vlax-safearray->list mx))
              (setq res (list ar (car mn) (car mx)))
            )
          )
        )
      )
      (if (not (vlax-erased-p cpy)) (vl-catch-all-apply 'vla-Delete (list cpy)))
      res
    )
  )
  )
  )
)

;;; Doc so trong text kieu "{\C2;MSS: +9.00}" -> 9.0 (nil neu khong co so)
(defun PL:MssValue (s / p c out stop)
  (setq p (vl-string-search "MSS" (strcase s)) out "" stop nil)
  (if p
    (progn
      (foreach c (vl-string->list (substr s (+ p 4)))
        (cond
          (stop nil)
          ((or (and (>= c 48) (<= c 57)) (= c 46) (and (= c 45) (= out "")))
            (setq out (strcat out (chr c))))
          ((and (> (strlen out) 0) (/= c 43) (/= c 32)) (setq stop T))
        )
      )
      (if (and (> (strlen out) 0) (numberp (distof out))) (distof out) nil))
    nil
  )
)

;;; Tim text mat so sanh "MSS: +9.00" trong cua so mat cat -> (y-text cao-do) hoac nil

;;; Y chuan cua MSS: canh tren 3DFACE (khung bang TN) ngay duoi text MSS; khong co -> Y cua text
(defun PL:MssFaceY (d / tx ty ss j yy best)
  ;; canh tren 3DFACE ngay duoi text MSS, nil neu khong co
  (setq tx (cadr (assoc 10 d)) ty (caddr (assoc 10 d)) best nil)
  (setq ss (ssget "_C" (list (- tx 0.5) (- ty (* 4.0 (PL:US)))) (list (+ tx 0.5) (+ ty 0.2)) '((0 . "3DFACE"))) j 0)
  (while (and ss (< j (sslength ss)))
    (setq yy (apply 'max (mapcar 'caddr (vl-remove-if-not '(lambda (x) (member (car x) '(10 11 12 13))) (entget (ssname ss j))))))
    (if (and (<= yy (+ ty 0.1)) (or (null best) (> yy best))) (setq best yy))
    (setq j (1+ j))
  )
  best
)

(defun PL:MssBaseY (d / y)
  (if (setq y (PL:MssFaceY d)) y (caddr (assoc 10 d)))
)

;;; Cao do mat tren lop (do sau dTop duoi be mat env) tai cach tim `dist` (m) ve ben sg (-1 trai / +1 phai)
;;; Cao do = MSS + (Y - Y_mss)/unitScale. nil neu thieu tim, mat so sanh hoac dist.
(defun PL:LayerTopElev (env dTop cx sg dist unitScale / x y)
  (if (and cx *PL:MSS* (numberp dist) (/= sg 0) env)
    (progn
      (setq x (+ cx (* sg dist unitScale)))
      (setq y (- (PL:EnvAtX env x) dTop))
      (+ (cadr *PL:MSS*) (/ (- y (car *PL:MSS*)) unitScale))
    )
    nil
  )
)

(defun PL:RowWithKm (rw km coc)
  (append (list (nth 0 rw) (nth 1 rw) (nth 2 rw) (nth 3 rw) (nth 4 rw) (nth 5 rw) (nth 6 rw))
          (list km (nth 8 rw) (nth 9 rw) (nth 10 rw) (nth 11 rw) (nth 12 rw) (nth 13 rw))
          (list (if coc coc "")))
)

(defun PL:NumStr (v prec) (if (numberp v) (rtos v 2 prec) ""))

(defun PL:RowCells (row prec)
  ;; Cac o (tru STT) theo thu tu cot
  (list (if (nth 14 row) (nth 14 row) "") (PL:RowKm row) (if (nth 8 row) (nth 8 row) "") (nth 1 row) (nth 2 row)
        (PL:NumStr (nth 5 row) prec)
        (PL:NumStr (nth 12 row) prec) (PL:NumStr (nth 13 row) prec)
        (PL:NumStr (nth 11 row) prec) (PL:NumStr (nth 9 row) prec) (PL:NumStr (nth 10 row) prec)
        (if (nth 15 row) "-" (PL:NumStr (nth 6 row) prec)))
)

;;; Dong "coc khong co lop": chi co Km + ten coc, cac so lieu de trong (nth 15 = co danh dau)
(defun PL:EmptyRow (km coc)
  (list nil "-" "-" nil nil nil 0.0 km "" nil nil nil nil nil (if coc coc "") T)
)

;;; Duong bao theo quet (sweep) tu danh sach doan (xa ya xb yb) co xa<xb.
;;; useMax = T: lay y lon nhat (bao tren), nil: y nho nhat. Tra list (x y) tang dan theo x.
;;; O(n log n) thay vi O(n^2) (moi x chi xet cac doan dang bao phu x).
(defun PL:EnvSweep (segs useMax / xs x sg ptr act ys y res)
  (foreach sg segs (setq xs (cons (car sg) (cons (caddr sg) xs))))
  (setq xs  (vl-sort xs '<)
        ptr (vl-sort segs '(lambda (a b) (< (car a) (car b)))))
  (foreach x xs
    (if (or (null res) (> (- x (car (car res))) 1e-4))
      (progn
        (while (and ptr (<= (- (car (car ptr)) 1e-6) x))
          (setq act (cons (car ptr) act) ptr (cdr ptr)))
        (setq act (vl-remove-if-not '(lambda (s) (>= (+ (caddr s) 1e-6) x)) act))
        (setq y nil)
        (foreach sg act
          (setq ys (+ (cadr sg) (* (/ (- (cadddr sg) (cadr sg)) (- (caddr sg) (car sg))) (- x (car sg)))))
          (if (or (null y) (if useMax (> ys y) (< ys y))) (setq y ys)))
        (if y (setq res (cons (list x y) res)))
      )
    )
  )
  (reverse res)
)

(defun PL:UpperEnv (rawPts x1 x2 / l p q xa ya xb yb tmp m segs)
  ;; Duong bao tren (top boundary) cua vung dap trong dai X [x1,x2]: list (x y) tang dan theo x
  (setq l rawPts)
  (while l
    (setq p (car l) q (if (cdr l) (cadr l) (car rawPts)))
    (setq xa (car p) ya (cadr p) xb (car q) yb (cadr q))
    (if (> xa xb) (setq tmp xa xa xb xb tmp tmp ya ya yb yb tmp))
    (if (and (> (- xb xa) 1e-6) (< xa x2) (> xb x1))
      (progn
        (setq m (/ (- yb ya) (- xb xa)))
        (if (< xa x1) (setq ya (+ ya (* m (- x1 xa))) xa x1))
        (if (> xb x2) (setq yb (+ ya (* m (- x2 xa))) xb x2))
        (setq segs (cons (list xa ya xb yb) segs))
      )
    )
    (setq l (cdr l))
  )
  (PL:EnvSweep segs T)
)

(defun PL:ProcessPolyline (doc ms plEnt regionIdx / plObj regArr baseReg minPt maxPt minX minY maxX maxY
                                        unitMode unitScale areaScale intervals totalLayers idx
                                        lyrLine lyrText drawLine
                                        prefix txtH prec lblFmt numTopDown
                                        results item zBot zTop dTop dBot dMid kLbl sliceReg layerReg boolRes areaRaw areaM2
                                        midPt tx ty cent idxNum idxStr lblStr txtObj regionLbl sideRows sd si x1 x2 cx env plPts aligned maxD hasCor pntInts pntFail pntReg iv subReg baseArea layerSum halfL halfR)
  (if (null *PL:CFG*) (PL:LoadConfigFromEnv))
  (setq plObj (vlax-ename->vla-object plEnt))
  (if (/= (vla-get-Closed plObj) :vlax-true)
    (progn
      (prompt "\n[C\U+1EA3nh b\U+00E1o] B\U+1ECF qua Polyline h\U+1EDF (ch\U+01B0a \U+0111\U+00F3ng k\U+00EDn).")
      nil
    )
    (progn
      ;; Tao Region goc
      (setq regArr (vl-catch-all-apply 'vlax-invoke (list ms 'AddRegion (list plObj))))
      (if (or (vl-catch-all-error-p regArr) (null regArr))
        (progn
          (prompt "\n[L\U+1ED7i] Kh\U+00F4ng th\U+1EC3 t\U+1EA1o Region t\U+1EEB Polyline (c\U+00F3 th\U+1EC3 t\U+1EF1 c\U+1EAFt nhau).")
          nil
        )
        (progn
          (setq baseReg (car regArr))
          (vla-GetBoundingBox baseReg 'minPt 'maxPt)
          (setq minPt (vlax-safearray->list minPt)
                maxPt (vlax-safearray->list maxPt)
                minX  (car minPt)
                minY  (cadr minPt)
                maxX  (car maxPt)
                maxY  (cadr maxPt)
          )

          ;; Cat pham vi vung dap theo dim PNT-FILL* (mat cat khong co dim nay da bi bo qua o PL:RunSections)
          (setq pntFail nil pntInts (if *PL:SEC* (PL:PntIntervals (car *PL:SEC*) (cadr *PL:SEC*)) nil))
          (if pntInts
            (progn
              (setq pntReg nil)
              (foreach iv pntInts
                (setq subReg (PL:MakeRectRegion ms (car iv) (- minY 5.0) (cadr iv) (+ maxY 5.0)))
                (if subReg
                  (if (null pntReg)
                    (setq pntReg subReg)
                    (progn
                      (vl-catch-all-apply 'vla-Boolean (list pntReg acUnion subReg))
                      (if (not (vlax-erased-p subReg)) (vl-catch-all-apply 'vla-Delete (list subReg)))
                    )
                  )
                )
              )
              (if pntReg
                (progn
                  (if (vl-catch-all-error-p (vl-catch-all-apply 'vla-Boolean (list baseReg acIntersection pntReg)))
                    (progn (setq pntFail T) (prompt "\n  [Loi] Khong cat duoc vung dap theo dim PNT-FILL.")))
                  (if (not (vlax-erased-p pntReg)) (vl-catch-all-apply 'vla-Delete (list pntReg)))
                )
              )
            )
          )

          (setq baseArea (vl-catch-all-apply 'vla-get-Area (list baseReg)))
          (if (or pntFail (vl-catch-all-error-p baseArea) (<= baseArea 1e-6))
            (progn
              (if (and baseReg (not (vlax-erased-p baseReg))) (vl-catch-all-apply 'vla-Delete (list baseReg)))
              (setq *PL:SKIP* (1+ (if *PL:SKIP* *PL:SKIP* 0)))
              (prompt "\n  [Bo qua] Vung dap nam ngoai pham vi dim PNT-FILL.")
              nil
            )
            (progn
              (vla-GetBoundingBox baseReg 'minPt 'maxPt)
              (setq minPt (vlax-safearray->list minPt)
                    maxPt (vlax-safearray->list maxPt)
                    minX  (car minPt)
                    minY  (cadr minPt)
                    maxX  (car maxPt)
                    maxY  (cadr maxPt)
              )

              ;; Lay duong bao tren cua chinh vung dap trong pham vi da cat theo dim PNT
              (setq env (PL:UpperEnv (PL:PlinePts plObj) minX maxX))
              (if (< (length env) 2)
                (setq env (PL:CoridorEnv minX maxX (- minY 1.0) (+ maxY (* 4.0 (PL:US)))))
              )

              (setq plPts (PL:ClipPtsToSpans (PL:PlinePts plObj) pntInts))
              (setq aligned (PL:AlignEnvAndDepths env plPts minX maxX minY maxY))
              (setq env (nth 0 aligned) maxD (nth 1 aligned) hasCor (nth 2 aligned))

          (setq unitMode  (PL:GetCfg "unit_mode"))
          (setq unitScale (cond ((= unitMode 1) 1000.0) ((= unitMode 2) 100.0) (T 1.0)))
          (setq areaScale (/ 1.0 (* unitScale unitScale)))

          (setq intervals (PL:BuildIntervals 0.0 maxD unitScale env))
          (setq totalLayers (length intervals))

          ;; Dam bao cac Layer dau ra
          (setq lyrLine  (PL:EnsureLayer doc "PL_DUONG_CHIA" 30))
          (setq lyrText  (PL:EnsureLayer doc "PL_TEXT"       2))

          (setq drawLine   (= (PL:GetCfg "draw_line") 1))
          (setq prefix     (PL:GetCfg "prefix"))
          (setq txtH       (PL:GetCfg "txt_h"))
          (setq prec       (PL:GetCfg "prec"))
          (setq lblFmt     (PL:GetCfg "label_fmt"))
          (setq numTopDown (= (PL:GetCfg "num_top_down") 1))
          (setq regionLbl  (strcat "V\U+00F9ng " (itoa regionIdx)))

          (setq idx 0 layerSum 0.0 halfL nil halfR nil)
          (if *PL:CX*
            (setq halfL (PL:MakeRectRegion ms (- minX 10.0) (- minY 1.0) *PL:CX* (+ maxY 1.0))
                  halfR (PL:MakeRectRegion ms *PL:CX* (- minY 1.0) (+ maxX 10.0) (+ maxY 1.0))))
          (foreach item intervals
            (setq idx (1+ idx))
            (setq zBot (nth 0 item)
                  zTop (nth 1 item)
                  kLbl (nth 2 item)
                  dTop (- maxD zTop)
                  dBot (- maxD zBot)
            )
            (setq idxNum (PL:LayerIdx intervals idx (= (PL:GetCfg "num_per_k") 1) numTopDown))
            (setq idxStr (itoa idxNum))

            ;; Cat Region bang dai song song bien env giua do sau dTop va dBot
            (setq sliceReg (PL:MakeSlopedStripRegion ms env dTop dBot))
            (if sliceReg
              (progn
                (setq layerReg (vla-Copy baseReg))
                (setq boolRes (vl-catch-all-apply 'vla-Boolean (list layerReg acIntersection sliceReg)))
                (if (and sliceReg (not (vlax-erased-p sliceReg)))
                  (vl-catch-all-apply 'vla-Delete (list sliceReg))
                )
                (setq areaRaw
                  (if (vl-catch-all-error-p boolRes)
                    boolRes
                    (vl-catch-all-apply 'vla-get-Area (list layerReg))
                  )
                )
              )
              (setq layerReg nil areaRaw nil)
            )

            (if (and layerReg areaRaw (not (vl-catch-all-error-p areaRaw)) (> areaRaw 1e-6))
              (progn
                (setq areaM2 (* areaRaw areaScale))
                (setq layerSum (+ layerSum areaM2))
                (setq sideRows nil cx *PL:CX*)
                (foreach sd (if cx (list (list "Tr\U+00E1i" -1) (list "Ph\U+1EA3i" 1)) (list (list "" 0)))
                  (setq si (PL:SideInfo layerReg (cadr sd) (cond ((< (cadr sd) 0) halfL) ((> (cadr sd) 0) halfR))))
                  (if si
                    (progn
                      (setq x1 (cadr si) x2 (caddr si))
                      (setq sideRows
                        (append sideRows
                          (list
                            (list (* (car si) areaScale) (car sd)
                                  (cond ((null cx) nil) ((< (cadr sd) 0) (/ (- cx x2) unitScale)) (T (/ (- x1 cx) unitScale)))
                                  (cond ((null cx) nil) ((< (cadr sd) 0) (/ (- cx x1) unitScale)) (T (/ (- x2 cx) unitScale)))
                                  (/ (- x2 x1) unitScale)
                                  (PL:LayerTopElev env dTop cx (cadr sd) (if cx (cond ((< (cadr sd) 0) (/ (- cx x2) unitScale)) (T (/ (- x1 cx) unitScale)))) unitScale)
                                  (PL:LayerTopElev env dTop cx (cadr sd) (if cx (cond ((< (cadr sd) 0) (/ (- cx x1) unitScale)) (T (/ (- x2 cx) unitScale)))) unitScale))))))
                  )
                )

                ;; Ve duong chia tai day lop dBot (tru day thap nhat)
                (if (and drawLine (< dBot (- maxD 1e-6)))
                  (PL:DrawSlopedCutLines ms plObj env dBot lyrLine pntInts)
                )

                ;; Tim toa do ghi chu tai phan rong nhat cua lop
                (setq dMid (* 0.5 (+ dTop dBot)))
                (setq midPt (PL:FindWidestMidPt ms plObj env dMid pntInts))
                (if midPt
                  (setq tx (car midPt) ty (cadr midPt))
                  (progn
                    (setq cent (vlax-safearray->list (vlax-variant-value (vla-get-Centroid layerReg))))
                    (setq tx (car cent) ty (cadr cent))
                  )
                )

                ;; Tao Boundary Polyline va/hoac Hatch
                (vla-Delete layerReg)

                ;; Ghi chu ten lop & dien tich
                (if (/= lblFmt 3)
                  (progn
                    (setq lblStr
                      (cond
                        ((= lblFmt 0) (strcat prefix idxStr " - S=" (rtos areaM2 2 prec) "m2"))
                        ((= lblFmt 1) (strcat prefix idxStr))
                        ((= lblFmt 2) (strcat prefix idxStr (if (/= kLbl "") (strcat " [" kLbl "]") "") " S=" (rtos areaM2 2 prec)))
                        ((= lblFmt 4) (strcat prefix idxStr " - d=" (rtos (/ (- dBot dTop) unitScale) 2 prec) "m"))
                        ((= lblFmt 5)
                          (strcat prefix idxStr " - B="
                            (rtos (apply '+ (mapcar '(lambda (r) (if (nth 4 r) (nth 4 r) 0.0)) sideRows)) 2 prec) "m"))
                        ((= lblFmt 6)
                          (strcat prefix idxStr " - "
                            (PL:JoinSides
                              (vl-remove-if-not '(lambda (r) (nth 2 r)) sideRows)
                              prec)))
                        (T "")
                      )
                    )
                    (setq txtObj (vla-AddText ms lblStr (vlax-3d-point (list tx ty 0.0)) txtH))
                    (vla-put-Layer txtObj lyrText)
                    (vla-put-Alignment txtObj acAlignmentMiddleCenter)
                    (vla-put-TextAlignmentPoint txtObj (vlax-3d-point (list tx ty 0.0)))
                  )
                )

                ;; Luu ket qua vao danh sach thong ke
                (foreach si sideRows
                  (setq results
                    (append results
                      (list
                        (list
                          regionLbl
                          (strcat prefix idxStr)
                          (if (= kLbl "") "-" kLbl)
                          (/ (- maxY dBot) unitScale)
                          (/ (- maxY dTop) unitScale)
                          (/ (- dBot dTop) unitScale)
                          (nth 0 si)
                          nil
                          (nth 1 si)
                          (nth 2 si)
                          (nth 3 si)
                          (nth 4 si)
                          (nth 5 si)
                          (nth 6 si)
                        )
                      )
                    )
                  )
                )
              )
              (if (and layerReg (not (vlax-erased-p layerReg)))
                (vl-catch-all-apply 'vla-Delete (list layerReg))
              )
            )
          )
          (if (and halfL (not (vlax-erased-p halfL))) (vl-catch-all-apply 'vla-Delete (list halfL)))
          (if (and halfR (not (vlax-erased-p halfR))) (vl-catch-all-apply 'vla-Delete (list halfR)))
          (if (> (abs (- layerSum (* baseArea areaScale))) (* 0.01 (* baseArea areaScale)))
            (prompt (strcat "\n[C\U+1EA3nh b\U+00E1o] " regionLbl ": t\U+1ED5ng di\U+1EC7n t\U+00EDch c\U+00E1c l\U+1EDBp " (rtos layerSum 2 3) " kh\U+00E1c di\U+1EC7n t\U+00EDch v\U+00F9ng \U+0111\U+1EAFp " (rtos (* baseArea areaScale) 2 3) " m2 (>1%).")))
          (vla-Delete baseReg)
          results
            )
          )
        )
      )
    )
  )
)

;;; ----------------------------------------------------------------------------
;;; 7. CHEN BANG THONG KE CAD & XUAT FILE CSV
;;; ----------------------------------------------------------------------------
(defun PL:FmtKm (km / k c ip fp)
  ;; Khong dung rtos de co dinh 2 chu so le (DIMZIN co the cat so 0 cuoi: "340.00" -> "340")
  (setq c (fix (+ 0.5 (* 100.0 (- km (* 1000.0 (fix (/ km 1000.0))))))))
  (setq k (fix (/ km 1000.0)))
  (if (>= c 100000) (setq c (- c 100000) k (1+ k)))
  (setq ip (itoa (/ c 100)) fp (itoa (rem c 100)))
  (while (< (strlen ip) 3) (setq ip (strcat "0" ip)))
  (while (< (strlen fp) 2) (setq fp (strcat "0" fp)))
  (strcat (itoa k) "+" ip "." fp)
)

(defun PL:RowKm (row)
  (if (and (nth 7 row) (numberp (nth 7 row))) (PL:FmtKm (nth 7 row)) "")
)

;;; Chuoi ly trinh cua cac dong: "Km 8+000.00 ~ 8+340.00" (hoac 1 Km); "" neu khong co Km
(defun PL:KmRangeStr (rows / kms lo hi)
  (setq kms (vl-remove-if-not 'numberp (mapcar '(lambda (r) (nth 7 r)) rows)))
  (if kms
    (progn
      (setq lo (apply 'min kms) hi (apply 'max kms))
      (if (< (- hi lo) 0.005)
        (strcat "Km " (PL:FmtKm lo))
        (strcat "Km " (PL:FmtKm lo) " ~ " (PL:FmtKm hi))))
    ""
  )
)

;;; Sap xep cac dong theo ly trinh tang dan (on dinh: cung Km giu nguyen thu tu; dong khong co Km xuong cuoi)
(defun PL:SortByKm (rows / i tagged)
  (setq i -1)
  (setq tagged (mapcar '(lambda (r) (setq i (1+ i)) (list (if (numberp (nth 7 r)) (nth 7 r) 1e99) i r)) rows))
  (mapcar 'caddr
    (vl-sort tagged
      '(lambda (a b) (or (< (car a) (car b)) (and (= (car a) (car b)) (< (cadr a) (cadr b)))))))
)

(defun PL:InsertCADTable (doc ms pt allRows prec txtH / lyrTbl nRows nCols rowH colW tbl r row sumArea stt hdr wid c cells)
  (setq lyrTbl (PL:EnsureLayer doc (if *PL:TBLLAYER* *PL:TBLLAYER* "PL_BANG_THONG_KE") 7))
  (setq nRows (+ (length allRows) 3)) ; Title + Header + Data + Total
  (setq hdr (list "STT" "T\U+00EAn c\U+1ECDc" "Km" "B\U+00EAn" "T\U+00EAn l\U+1EDBp" "\U+0110\U+1ED9 ch\U+1EB7t"
                  "Chi\U+1EC1u d\U+00E0y (m)"
                  "Cao \U+0111\U+1ED9 g\U+1EA7n (m)" "Cao \U+0111\U+1ED9 xa (m)"
                  "B\U+1EC1 r\U+1ED9ng (m)" "C\U+00E1ch tim g\U+1EA7n (m)" "C\U+00E1ch tim xa (m)"
                  "Di\U+1EC7n t\U+00EDch (m\U+00B2)"))
  (setq wid (list 6.0 10.0 12.0 7.0 14.0 9.0 13.0 14.0 14.0 13.0 15.0 15.0 15.0))
  (setq nCols (length hdr))
  (setq rowH (* txtH 1.8))
  (setq colW (* txtH 12.0))

  (setq tbl (vl-catch-all-apply 'vla-AddTable
              (list ms (vlax-3d-point pt) nRows nCols rowH colW)))
  (if (vl-catch-all-error-p tbl)
    (prompt "\n[L\U+1ED7i] Kh\U+00F4ng th\U+1EC3 t\U+1EA1o AutoCAD Table tr\U+00EAn phi\U+00EAn b\U+1EA3n CAD n\U+00E0y.")
    (progn
      (vla-put-Layer tbl lyrTbl)
      (vla-put-RegenerateTableSuppressed tbl :vlax-true)
      (if *PL:TBLSTYLE* (vl-catch-all-apply 'vla-SetTextStyle (list tbl 7 *PL:TBLSTYLE*))) ; 7 = tieu de + dau cot + du lieu
      (setq c 0)
      (foreach w wid (vla-SetColumnWidth tbl c (* txtH w)) (setq c (1+ c)))
      ;; Le o nho + chieu cao hang vua chu: bang co chu cao bang chu nhan lop
      (vl-catch-all-apply 'vla-put-HorzCellMargin (list tbl (* txtH 0.25)))
      (vl-catch-all-apply 'vla-put-VertCellMargin (list tbl (* txtH 0.25)))
      (setq c 0)
      (repeat nRows (vl-catch-all-apply 'vla-SetRowHeight (list tbl c (* txtH 1.8))) (setq c (1+ c)))

      (vla-SetText tbl 0 0
        (strcat (if *PL:TBLTITLE* *PL:TBLTITLE* "B\U+1EA2NG TH\U+1ED0NG K\U+00CA PH\U+00C2N L\U+1EDAP \U+0110\U+1EA4T \U+0110\U+1EAEP")
                (if (/= (PL:KmRangeStr allRows) "") (strcat " - " (PL:KmRangeStr allRows)) "")))
      (vla-SetCellTextHeight tbl 0 0 txtH)

      (setq c 0)
      (foreach h hdr
        (vla-SetText tbl 1 c h)
        (vla-SetCellTextHeight tbl 1 c txtH)
        (vla-SetCellAlignment tbl 1 c acMiddleCenter)
        (setq c (1+ c))
      )

      (setq r 2 stt 1 sumArea 0.0)
      (foreach row allRows
        (vla-SetText tbl r 0 (itoa stt))
        (vla-SetCellTextHeight tbl r 0 txtH)
        (vla-SetCellAlignment tbl r 0 acMiddleCenter)
        (setq c 1)
        (foreach s (PL:RowCells row prec)
          (vla-SetText tbl r c s)
          (vla-SetCellTextHeight tbl r c txtH)
          (vla-SetCellAlignment tbl r c acMiddleCenter)
          (setq c (1+ c))
        )
        (setq sumArea (+ sumArea (nth 6 row)))
        (setq stt (1+ stt))
        (setq r (1+ r))
      )

      (vla-MergeCells tbl r r 0 (- nCols 2))
      (vla-SetText tbl r 0 "T\U+1ED4NG C\U+1ED8NG DI\U+1EC6N T\U+00CDCH")
      (vla-SetText tbl r (1- nCols) (rtos sumArea 2 prec))
      (vla-SetCellTextHeight tbl r 0 txtH)
      (vla-SetCellTextHeight tbl r (1- nCols) txtH)
      (vla-SetCellAlignment tbl r 0 acMiddleCenter)
      (vla-SetCellAlignment tbl r (1- nCols) acMiddleCenter)

      (vla-put-RegenerateTableSuppressed tbl :vlax-false)
      (vla-Update tbl)
    )
  )
)

(defun PL:WriteUtf8 (path lines / tmp ps f sh r ok)
  ;; write-line cua AutoLISP ghi ky tu ngoai ASCII thanh "\U+XXXX"; PowerShell doi lai thanh ky tu that va luu UTF-16 co BOM, phan cach tab
  ;; (Excel doc dung tieng Viet). ADODB.Stream khong dung duoc vi doi chuoi qua ANSI lam mat dau. Tra ve T neu thanh cong.
  (setq tmp (strcat path ".tmp") ps (strcat (getenv "TEMP") "\\pl_utf8.ps1"))
  (if (setq f (open tmp "w"))
    (progn
      (foreach ln lines (write-line ln f))
      (close f)
      (if (setq f (open ps "w"))
        (progn
          (write-line "param($i,$o)" f)
          (write-line "$t=[IO.File]::ReadAllText($i)" f)
          (write-line "$t=[regex]::Replace($t,'\\\\U\\+([0-9A-Fa-f]{4})',{param($m) [char]::ConvertFromUtf32([Convert]::ToInt32($m.Groups[1].Value,16))})" f)
          ;; File .dcl: giu nguyen noi dung, luu UTF-8 co BOM (load_dialog khong doc duoc UTF-16)
          (write-line "if($o -like '*.dcl'){[IO.File]::WriteAllText($o,$t,(New-Object Text.UTF8Encoding $true)); exit 0}" f)
          (write-line "$r=foreach($l in ($t -split '\\r?\\n')){ if($l -ne '' -and $l -ne 'sep=,'){ (([regex]::Split($l,',(?=(?:[^\"]*\"[^\"]*\")*[^\"]*$)') | ForEach-Object { if($_.StartsWith('\"')){$_.Substring(1,$_.Length-2).Replace('\"\"','\"')}else{$_} }) -join [char]9) } }" f)
          (write-line "[IO.File]::WriteAllText($o,(($r -join \"`r`n\")+\"`r`n\"),(New-Object Text.UnicodeEncoding $false,$true))" f)
          (close f)
          (setq sh (vl-catch-all-apply 'vlax-create-object '("WScript.Shell")))
          (if (not (vl-catch-all-error-p sh))
            (progn
              (setq r (vl-catch-all-apply 'vlax-invoke-method
                        (list sh 'Run
                              (strcat "powershell -NoProfile -ExecutionPolicy Bypass -File \"" ps "\" \"" tmp "\" \"" path "\"")
                              0 :vlax-true)))
              (vl-catch-all-apply 'vlax-release-object (list sh))
              (setq ok (and (not (vl-catch-all-error-p r)) (= r 0)))
            )
          )
        )
      )
      (vl-file-delete tmp)
      ok
    )
    nil
  )
)

(defun PL:CsvQ (x)
  ;; boc dau nhay kep neu o co dau phay / nhay kep
  (if (or (vl-string-search "," x) (vl-string-search "\"" x))
    (strcat "\"" (vl-string-subst "\"\"" "\"" x) "\"")
    x)
)

(defun PL:JoinComma (l / s)
  (setq s (PL:CsvQ (car l)))
  (foreach x (cdr l) (setq s (strcat s "," (PL:CsvQ x))))
  s
)

;;; Loc dong ket qua theo ben: mode 0 = tat ca, 1 = chi Trai, 2 = chi Phai.
;;; Dong khong co ben (khong dat tim, ben = "") duoc giu nguyen.
(defun PL:FilterSide (rows mode / want)
  (if (or (null mode) (= mode 0))
    rows
    (progn
      (setq want (if (= mode 1) "Tr\U+00E1i" "Ph\U+1EA3i"))
      (vl-remove-if-not '(lambda (r) (member (nth 8 r) (list want ""))) rows)
    )
  )
)

(defun PL:ExportCSV (allRows prec / kms lo hi defName csvPath f row sumArea stt lines)
  (setq kms (vl-remove-if-not 'numberp (mapcar '(lambda (r) (nth 7 r)) allRows)))
  (setq defName (strcat (getvar "DWGPREFIX") (if *PL:CSVNAME* *PL:CSVNAME* "ThongKe_PhanLop")
                        (if kms
                          (progn
                            (setq lo (apply 'min kms) hi (apply 'max kms))
                            (if (< (- hi lo) 0.005)
                              (strcat "_Km" (PL:FmtKm lo))
                              (strcat "_Km" (PL:FmtKm lo) "_Km" (PL:FmtKm hi))))
                          "")
                        ".csv"))
  (setq csvPath (getfiled "L\U+01B0u file th\U+1ED1ng k\U+00EA CSV (Excel)" defName "csv" 1))
  (if csvPath
    (progn
      (setq lines (list "sep=," "STT,T\U+00EAn c\U+1ECDc,Km,B\U+00EAn,T\U+00EAn l\U+1EDBp,\U+0110\U+1ED9 ch\U+1EB7t,Chi\U+1EC1u d\U+00E0y (m),Cao \U+0111\U+1ED9 g\U+1EA7n (m),Cao \U+0111\U+1ED9 xa (m),B\U+1EC1 r\U+1ED9ng (m),C\U+00E1ch tim g\U+1EA7n (m),C\U+00E1ch tim xa (m),Di\U+1EC7n t\U+00EDch (m2)"))
      (setq stt 1 sumArea 0.0)
      (foreach row allRows
        (setq lines
          (append lines
            (list (strcat (itoa stt) "," (PL:JoinComma (PL:RowCells row prec))))))
        (setq sumArea (+ sumArea (nth 6 row)))
        (setq stt (1+ stt))
      )
      (setq lines (append lines (list (strcat "T\U+1ED4NG C\U+1ED8NG,,,,,,,,,,,," (rtos sumArea 2 prec)))))
      (if (PL:WriteUtf8 csvPath lines)
        (prompt (strcat "\n\U+0110\U+00E3 xu\U+1EA5t file CSV th\U+00E0nh c\U+00F4ng: " csvPath))
        (if (setq f (open csvPath "w"))
          (progn
            (foreach ln lines (write-line ln f))
            (close f)
            (prompt (strcat "\n\U+0110\U+00E3 xu\U+1EA5t file CSV th\U+00E0nh c\U+00F4ng: " csvPath))
          )
          (alert "Kh\U+00F4ng th\U+1EC3 ghi file CSV (c\U+00F3 th\U+1EC3 file \U+0111ang m\U+1EDF trong Excel)!")
        )
      )
    )
  )
)

;;; ----------------------------------------------------------------------------
;;; MCN TRONG HOP THOAI + TU DOC LY TRINH TU TEXT DA CHON
;;; ----------------------------------------------------------------------------
(defun PL:ProfileByIdx (i)
  (if (and (>= i 1) (<= i (length PL:MCN-TABLE)) (PL:McnOn (nth (1- i) PL:MCN-TABLE))) (nth (1- i) PL:MCN-TABLE) nil)
)

(defun PL:ApplyProfile (p)
  (PL:SetCfg "mode_k" 1)
  (PL:SetCfg "h_k95" (nth 4 p))
  (PL:SetCfg "h_k98" 0.2)
  (PL:SetCfg "total_k98" (nth 5 p))
)

;; Chon loai trong hop thoai -> dien san cac o thong so
(defun PL:OnMcnTile (/ p)
  (setq p (PL:ProfileByIdx (atoi (get_tile "mcn_type"))))
  (if p
    (progn
      (set_tile "mode_k98_k95" "1")
      (set_tile "mode_uniform" "0")
      (mode_tile "total_k98" 0)
      (mode_tile "h_k98" 0)
      (set_tile "h_k95" (rtos (nth 4 p) 2 4))
      (set_tile "total_k98" (rtos (nth 5 p) 2 4))
      (set_tile "h_k98" "0.2")
    )
  )
)

;; Ten coc tu text mat cat dang "Coc: C1\PKm: 8+020.00" -> "C1"; "" neu khong co
(defun PL:ExtractCocName (s / pos seg r)
  (setq r "")
  (while (and s (/= s ""))
    (if (setq pos (vl-string-search "\\P" s))
      (setq seg (substr s 1 pos) s (substr s (+ pos 3)))
      (setq seg s s nil))
    (if (and (= r "") (wcmatch seg "*[Cc]*[Cc]:*") (not (wcmatch (strcase (substr seg 1 (vl-string-position 58 seg))) "*KM*")))
      (setq r (vl-string-trim " \t" (substr seg (+ (vl-string-position 58 seg) 2)))))
  )
  r
)

;; Tim ly trinh dang "9+640", "Km10+53,47" trong chuoi -> met, hoac nil
(defun PL:ExtractKm (s / pos st en a b r c)
  (setq pos 0 r nil)
  (if (or (wcmatch (strcase s) "*KM*") (wcmatch s "#*+#*"))
    (while (and (not r) (setq pos (vl-string-search "+" s pos)))
      (setq st pos)
      (while (and (>= st 1) (wcmatch (substr s st 1) "#")) (setq st (1- st)))
      (setq a (substr s (1+ st) (- pos st)))
      (setq en (+ pos 2))
      (while (and (<= en (strlen s))
                  (progn (setq c (substr s en 1)) (or (wcmatch c "#") (= c ",") (= c "."))))
        (setq en (1+ en))
      )
      (setq b (substr s (+ pos 2) (- en (+ pos 2))))
      (if (and (> (strlen a) 0) (> (strlen b) 0) (wcmatch (substr b 1 1) "#"))
        (setq r (+ (* 1000.0 (atof a)) (atof (vl-string-translate "," "." b))))
      )
      (setq pos (1+ pos))
    )
  )
  r
)

(defun PL:FilterSS (ss types / res i e)
  (if ss
    (progn
      (setq res (ssadd) i 0)
      (while (< i (sslength ss))
        (setq e (ssname ss i))
        (if (member (cdr (assoc 0 (entget e))) types) (ssadd e res))
        (setq i (1+ i))
      )
      (if (> (sslength res) 0) res nil)
    )
    nil
  )
)

;; Ap dung MCN theo o chon trong hop thoai (hoac tu doc Km trong text da chon)
(defun PL:McnFromSel (ss / idx p i e s km kms pf)
  (setq *PL:SAND* nil *PL:SANDY* nil)
  (setq idx (PL:GetCfg "mcn_type"))
  (cond
    ((and (= idx 0) ss)
      (setq i 0)
      (while (< i (sslength ss))
        (setq e (entget (ssname ss i)))
        (if (member (cdr (assoc 0 e)) '("TEXT" "MTEXT"))
          (if (setq km (PL:ExtractKm (cdr (assoc 1 e))))
            (setq kms (cons km kms))
          )
        )
        (setq i (1+ i))
      )
      (if kms
        (progn
          (setq kms (reverse kms))
          (setq p (PL:FindMCN (car kms)))
          (foreach km kms
            (if (not (equal (PL:FindMCN km) p))
              (setq pf T)
            )
          )
          (if p
            (progn
              (PL:ApplyProfile p)
              (prompt (strcat "\n[MCN] \U+0110\U+1ECDc \U+0111\U+01B0\U+1EE3c Km " (rtos (car kms) 2 2) " m -> " (nth 1 p)))
              (if pf (prompt "\n[C\U+1EA3nh b\U+00E1o] V\U+00F9ng ch\U+1ECDn ch\U+1EE9a nhi\U+1EC1u lo\U+1EA1i MCN, \U+0111ang d\U+00F9ng lo\U+1EA1i c\U+1EE7a Km \U+0111\U+1EA7u ti\U+00EAn. N\U+00EAn qu\U+00E9t t\U+1EEBng nh\U+00F3m c\U+00F9ng lo\U+1EA1i."))
              (if (/= (nth 7 p) "") (prompt (strcat "\n[L\U+01B0u \U+00FD] " (nth 7 p))))
            )
            (prompt (strcat "\n[MCN] Km " (rtos (car kms) 2 2) " m ch\U+01B0a thu\U+1ED9c lo\U+1EA1i MCN n\U+00E0o, d\U+00F9ng th\U+00F4ng s\U+1ED1 trong h\U+1ED9p tho\U+1EA1i."))
          )
        )
        (prompt "\n[MCN] Kh\U+00F4ng th\U+1EA5y text l\U+00FD tr\U+00EDnh (Km) trong v\U+00F9ng ch\U+1ECDn, d\U+00F9ng th\U+00F4ng s\U+1ED1 trong h\U+1ED9p tho\U+1EA1i.")
      )
    )
    ((setq p (PL:ProfileByIdx idx))
      (prompt (strcat "\n[MCN] \U+00C1p d\U+1EE5ng: " (nth 1 p)))
    )
  )
  (if p (setq *PL:SAND* (nth 6 p)))
  (princ)
)

;;; Doc bien hatch truc tiep tu DXF (khong dung lenh AutoCAD) -> polyline kin tam (ename) hoac nil
(defun PL:Dist2d (a b) (distance (list (car a) (cadr a)) (list (car b) (cadr b))))

(defun PL:PolyArea (pts / s l p q)
  (setq s 0.0 l pts)
  (while l
    (setq p (car l) q (if (cdr l) (cadr l) (car pts)))
    (setq s (+ s (- (* (car p) (cadr q)) (* (car q) (cadr p)))))
    (setq l (cdr l))
  )
  (abs (/ s 2.0))
)

(defun PL:LoopPts (flag items / pts it groups g edges ty c r a1 a2 ccw k n e)
  (cond
    ((/= 0 (logand flag 2))
      (foreach it items
        (if (= (car it) 10) (setq pts (cons (list (cadr it) (caddr it)) pts)))
      )
      (setq pts (reverse pts))
    )
    (T
      ;; tach thanh cac nhom theo ma 72 (kieu canh)
      (foreach it items
        (cond
          ((= (car it) 72) (if g (setq groups (cons (reverse g) groups))) (setq g (list it)))
          ((= (car it) 93) nil)
          (g (setq g (cons it g)))
        )
      )
      (if g (setq groups (cons (reverse g) groups)))
      (setq groups (reverse groups))
      (foreach g groups
        (setq ty (cdr (assoc 72 g)))
        (setq e nil)
        (cond
          ((= ty 1)
            (setq e (list (cdr (assoc 10 g)) (cdr (assoc 11 g))))
          )
          ((= ty 2)
            (setq c (cdr (assoc 10 g)) r (cdr (assoc 40 g))
                  a1 (* (cdr (assoc 50 g)) (/ pi 180.0)) a2 (* (cdr (assoc 51 g)) (/ pi 180.0))
                  ccw (cdr (assoc 73 g)))
            (if (= ccw 0)
              (if (> a2 a1) (setq a2 (- a2 (* 2 pi))))
              (if (< a2 a1) (setq a2 (+ a2 (* 2 pi))))
            )
            (setq k 0 n 12)
            (while (<= k n)
              (setq e (append e (list (list (+ (car c) (* r (cos (+ a1 (* (- a2 a1) (/ k (float n))))))) (+ (cadr c) (* r (sin (+ a1 (* (- a2 a1) (/ k (float n)))))))))))
              (setq k (1+ k))
            )
          )
          ((= ty 3) (setq e (list (cdr (assoc 10 g)) (cdr (assoc 11 g)))))
        )
        (if e
          (progn
            (setq e (mapcar '(lambda (q) (list (car q) (cadr q))) e))
            (cond
              ((null pts) (setq pts e))
              ((<= (PL:Dist2d (last pts) (car e)) (PL:Dist2d (last pts) (last e)))
                (setq pts (append pts (if (< (PL:Dist2d (last pts) (car e)) 1e-6) (cdr e) e))))
              (T (setq e (reverse e))
                 (setq pts (append pts (if (< (PL:Dist2d (last pts) (car e)) 1e-6) (cdr e) e))))
            )
          )
        )
      )
    )
  )
  pts
)

(defun PL:MakeClosedPline (pts / )
  (entmakex
    (append
      (list '(0 . "LWPOLYLINE") '(100 . "AcDbEntity") '(100 . "AcDbPolyline")
            (cons 90 (length pts)) '(70 . 1))
      (mapcar '(lambda (q) (list 10 (car q) (cadr q))) pts)
    )
  )
)

(defun PL:HatchToPlines (ent)
  ;; Tra ve danh sach ename polyline kin tu cac vong bien ngoai cua Hatch
  (vl-remove nil (mapcar 'PL:MakeClosedPline (PL:HatchOuterPts ent)))
)

;; Danh sach cac vong bien ngoai cua Hatch, moi vong la danh sach diem ((x y) ...)
(defun PL:HatchOuterPts (ent / d it loops cur curF curI flag outers allPls pts pe)
  ;; Lay tat ca cac vong bien ngoai cua Hatch (tranh bo sot vung roi nhau, loc bo dao ben trong)
  ;; Moi vong: (flag . cac-muc-DXF); gom bang cons + reverse (tranh append O(n^2))
  (setq d (entget ent))
  (foreach it d
    (cond
      ((= (car it) 92) (if curF (setq loops (cons (cons curF (reverse curI)) loops))) (setq curF (cdr it) curI nil))
      ((and curF (= (car it) 97)) (setq loops (cons (cons curF (reverse curI)) loops)) (setq curF nil curI nil))
      ((and curF (member (car it) '(72 73 93 10 11 40 50 51)))
        (setq curI (cons it curI)))
    )
  )
  (if curF (setq loops (cons (cons curF (reverse curI)) loops)))
  (foreach cur loops
    (setq flag (car cur) pts (PL:LoopPts flag (cdr cur)))
    (if (and pts (>= (length pts) 3) (> (PL:PolyArea pts) 1e-4))
      (progn
        (setq allPls (cons (list flag (PL:PolyArea pts) pts) allPls))
        (if (or (/= 0 (logand flag 1)) (/= 0 (logand flag 16)))
          (setq outers (cons pts outers))
        )
      )
    )
  )
  (if (and (null outers) allPls)
    (progn
      ;; Fallback: lay vong lon nhat neu khong co co External/Outermost
      (setq allPls (vl-sort allPls '(lambda (a b) (> (cadr a) (cadr b)))))
      (setq outers (list (caddr (car allPls))))
    )
  )
  outers
)

;;; Xu ly danh sach hatch: tao polyline bien roi phan lop. Tra (rows temps regIdx)
(defun PL:ProcessHatchSS (doc ms ss regIdx / i ent pes pe res rows temps n)
  (setq i 0 n (sslength ss))
  (while (< i n)
    (setq ent (ssname ss i))
    (prompt (strcat "\n  Hatch " (itoa (1+ i)) "/" (itoa n) " ..."))
    ;; Vung cat chi phan lop khi MCN dang ap dung co dap cat (loai 3 bat); neu khong -> bo qua vung cat
    (setq *PL:CURSAND* (if (member ent *PL:SANDH*) T nil))
    (setq pes (if (and *PL:CURSAND* (not *PL:SAND*)) nil (PL:HatchToPlines ent)))
    (if pes
      (foreach pe pes
        (setq temps (cons pe temps))
        (setq regIdx (1+ regIdx))
        (setq res (PL:ProcessPolyline doc ms pe regIdx))
        (if res (setq rows (append rows res)))
      )
      (if *PL:CURSAND*
        (prompt "\n  [Bo qua] Vung cat: MCN dang ap dung khong co dap cat.")
        (prompt "\n[C\U+1EA3nh b\U+00E1o] Kh\U+00F4ng \U+0111\U+1ECDc \U+0111\U+01B0\U+1EE3c bi\U+00EAn Hatch n\U+00E0y, b\U+1ECF qua.")
      )
    )
    (setq i (1+ i))
  )
  (setq *PL:CURSAND* nil)
  (list rows temps regIdx)
)

(defun PL:ParseNumStr (s / t0 c i ok)
  ;; Phan tich chuoi so thap phan (ho tro dau cham/phay, 1-4 chu so le, co the kem m2)
  (setq t0 (vl-string-trim " " (vl-string-translate "," "." s)))
  (if (wcmatch (strcase t0) "*M2")
    (setq t0 (vl-string-trim " " (substr t0 1 (- (strlen t0) 2)))))
  (if (> (strlen t0) 0)
    (progn
      (setq ok T i 1)
      (while (and ok (<= i (strlen t0)))
        (setq c (substr t0 i 1))
        (if (not (or (wcmatch c "#") (= c "."))) (setq ok nil))
        (setq i (1+ i)))
      (if (and ok (wcmatch t0 "*#*")) (atof t0) nil))
    nil
  )
)

(defun PL:TextPos (d / typ)
  (setq typ (cdr (assoc 0 d)))
  (if (and (= typ "TEXT")
           (or (and (assoc 72 d) (/= (cdr (assoc 72 d)) 0))
               (and (assoc 73 d) (/= (cdr (assoc 73 d)) 0)))
           (assoc 11 d))
    (cdr (assoc 11 d))
    (cdr (assoc 10 d))
  )
)

;;; Tim cac hatch co dien tich khop dong "S. Dap dat Cx" trong bang dien tich cua mat cat
(defun PL:SSToList (ss / i l)
  ;; tap chon -> danh sach ename (tranh tao nhieu tap chon: AutoCAD gioi han so tap chon mo)
  (if (listp ss)
    ss
    (progn (setq i 0) (while (< i (sslength ss)) (setq l (cons (ssname ss i) l) i (1+ i))) (reverse l))
  )
)

(defun PL:FillHatches (ss / i e d typ lbl vals txts r pt best bx v bv res ar hl ex bh bd lst recs vp h ar1)
  (setq *PL:CIVIL* nil *PL:SKIP* 0 *PL:SANDH* nil)
  (if (and ss (setq lst (PL:SSToList ss)))
    (progn
      ;; gom toan bo text: (x y chuoi)
      (foreach e lst
        (setq d (entget e) typ (cdr (assoc 0 d)))
        (if (member typ '("TEXT" "MTEXT"))
          (progn
            (setq pt (PL:TextPos d))
            (setq txts (cons (list (car pt) (cadr pt) (cdr (assoc 1 d))) txts))
          )
        )
      )
      ;; moi nhan "S. Dap nen duong" hoac "S. Dap dat C?" -> gia tri o cung hang, ben phai, gan nhat va la so
      (foreach lbl txts
        (if (or (wcmatch (strcase (caddr lbl)) "S. *P N*N*")
                (wcmatch (strcase (caddr lbl)) "S. *P B* *T Y*")
                (wcmatch (strcase (caddr lbl)) "S. *P *T C#"))
          (progn
            (setq best nil bx 1e9 bv nil)
            (foreach r txts
              (if (and (< (abs (- (cadr r) (cadr lbl))) 0.05)
                       (> (car r) (car lbl))
                       (< (- (car r) (car lbl)) bx)
                       (setq v (PL:ParseNumStr (caddr r)))
                       (< v 1e6))
                (setq best r bx (- (car r) (car lbl)) bv v)
              )
            )
            (if (and best bv (> bv 0.005))
              (setq vals (cons (cons (caddr lbl) bv) vals))
            )
          )
        )
      )
      (if vals
        (progn
          (setq res (ssadd) hl nil)
          (foreach e lst
            (if (= (cdr (assoc 0 (entget e))) "HATCH")
              (progn
                (setq ar (vl-catch-all-apply 'vla-get-Area (list (vlax-ename->vla-object e))))
                (if (numberp ar) (setq hl (cons (cons e ar) hl)))
              )
            )
          )
          ;; khop chinh xac (<0.01); gia tri khong co hatch khop -> lay hatch gan nhat
          ;; (lech <= 25%) vi text bang dien tich la so lieu dung, hatch co the da bi sua
          (foreach vp vals
            (setq v (cdr vp) ex nil ar1 nil)
            (foreach h hl
              (if (< (abs (- v (cdr h))) 0.01) (progn (setq ex T ar1 (cdr h)) (ssadd (car h) res) (if (wcmatch (strcase (car vp)) "S. *P B* *T Y*") (setq *PL:SANDH* (cons (car h) *PL:SANDH*))))))
            (if (not ex)
              (progn
                (setq bh nil bd 1e9)
                (foreach h hl
                  (if (and (< (abs (- v (cdr h))) bd)
                           (<= (abs (- v (cdr h))) (* 0.25 v))
                           (not (ssmemb (car h) res)))
                    (setq bh h bd (abs (- v (cdr h))))))
                (if bh (progn (ssadd (car bh) res) (setq ar1 (cdr bh)) (if (wcmatch (strcase (car vp)) "S. *P B* *T Y*") (setq *PL:SANDH* (cons (car bh) *PL:SANDH*)))))
              )
            )
            (setq recs (cons (list (car vp) v ar1) recs))
          )
          ;; moi dong text Civil: (ten gia-tri dien-tich-hatch-hoac-nil) de doi chieu tung hatch
          (setq *PL:CIVIL* (reverse recs))
          (if (> (sslength res) 0) res nil)
        )
        nil
      )
    )
    nil
  )
)

;;; ----------------------------------------------------------------------------
;;; Doi chieu tung hatch voi tung dong text Civil (*PL:CIVIL* tu PL:FillHatches)
(defun PL:CheckCivil (km / n ok rc dv nm)
  (setq n 0 ok 0)
  (foreach rc *PL:CIVIL*
    (setq nm (vl-string-trim " " (vl-string-left-trim "S." (car rc))))
    (cond
      ((null (caddr rc))
        (setq n (1+ n))
        (prompt (strcat "\n[C\U+1EA3nh b\U+00E1o] Km " (rtos km 2 2) ": '" (car rc) "' = " (rtos (cadr rc) 2 2)
                        " m2 kh\U+00F4ng c\U+00F3 hatch t\U+01B0\U+01A1ng \U+1EE9ng.")))
      (T
        (setq dv (* 100.0 (/ (abs (- (caddr rc) (cadr rc))) (cadr rc))))
        (if (and (> dv 1.0) (>= (abs (- (caddr rc) (cadr rc))) 0.01))
          (progn
            (setq n (1+ n))
            (prompt (strcat "\n[C\U+1EA3nh b\U+00E1o] Km " (rtos km 2 2) ": '" (car rc) "' text " (rtos (cadr rc) 2 2)
                            " m2, hatch " (rtos (caddr rc) 2 2) " m2 (l\U+1EC7ch " (rtos dv 2 1) "%).")))
          (setq ok (1+ ok)))))
  )
  (if (and (> ok 0) (= n 0))
    (prompt (strcat "\n[\U+0110\U+1ED1i chi\U+1EBFu] Km " (rtos km 2 2) ": " (itoa ok) " d\U+00F2ng text Civil kh\U+1EDBp v\U+1EDBi hatch"
                    (if (and *PL:SKIP* (> *PL:SKIP* 0))
                      (strcat " (" (itoa *PL:SKIP*) " v\U+00F9ng b\U+1ECF qua do ngo\U+00E0i ph\U+1EA1m vi dim PNT-FILL, ch\U+01B0a ph\U+00E2n l\U+1EDBp)")
                      "."))))
  n
)

;;; NHIEU MAT CAT: moi mat cat co text "Km: 8+027.95" rieng -> loai MCN rieng
;;; ----------------------------------------------------------------------------
(defun PL:Sections (ss / i e d km pt res dup r)
  (setq i 0)
  (while (and ss (< i (sslength ss)))
    (setq e (ssname ss i) d (entget e))
    (if (member (cdr (assoc 0 d)) '("TEXT" "MTEXT"))
      (if (and (wcmatch (strcase (cdr (assoc 1 d))) "*KM*")
               (setq km (PL:ExtractKm (cdr (assoc 1 d)))))
        (progn
          (setq pt (PL:TextPos d) dup nil)
          (foreach r res
            (if (and (equal (car r) km 1e-3)
                     (< (abs (- (cadr r) (car pt))) 1.0)
                     (< (abs (- (caddr r) (cadr pt))) 1.0))
              (setq dup T)
            )
          )
          (if (not dup)
            (setq res (cons (list km (car pt) (cadr pt) (PL:ExtractCocName (cdr (assoc 1 d)))) res))
          )
        )
      )
    )
    (setq i (1+ i))
  )
  (reverse res)
)

(defun PL:SecIndex (x y secs / k best bd d s)
  (setq k 0 best nil bd 1e99)
  (foreach s secs
    (if (< (abs (- x (cadr s))) (* 42.0 (PL:US)))
      (progn
        (setq d (abs (- y (- (caddr s) (* 3.5 (PL:US))))))
        (if (< d bd) (setq bd d best k))
      )
    )
    (setq k (1+ k))
  )
  best
)

(defun PL:HatchCenter (e / obj mn mx r)
  (setq obj (vlax-ename->vla-object e))
  (setq r (vl-catch-all-apply 'vla-GetBoundingBox (list obj 'mn 'mx)))
  (if (vl-catch-all-error-p r)
    nil
    (progn
      (setq mn (vlax-safearray->list mn) mx (vlax-safearray->list mx))
      (list (/ (+ (car mn) (car mx)) 2.0) (/ (+ (cadr mn) (cadr mx)) 2.0))
    )
  )
)

;;; So thu tu lop thu idx (1..n): perK = danh so rieng theo tung loai K, topDown = tu tren xuong
(defun PL:LayerIdx (intervals idx perK topDown / k same n i)
  (if perK
    (progn
      (setq k (nth 2 (nth (1- idx) intervals)))
      (setq same (vl-remove-if-not '(lambda (it) (equal (nth 2 it) k)) intervals))
      (setq n (length same))
      (setq i (length (vl-remove-if-not '(lambda (it) (equal (nth 2 it) k)) (PL:TakeN intervals idx))))
      (if topDown (1+ (- n i)) i))
    (if topDown (1+ (- (length intervals) idx)) idx)))

;;; N phan tu dau cua danh sach
(defun PL:TakeN (l n / r)
  (while (and l (> n 0)) (setq r (cons (car l) r) l (cdr l) n (1- n)))
  (reverse r)
)

(defun PL:NthSet (l n v / i r)
  (setq i 0)
  (foreach x l (setq r (cons (if (= i n) v x) r) i (1+ i)))
  (reverse r)
)

;; Chia cac text/hatch cua vung chon theo tung mat cat (moi mat cat 1 tap chon)
(defun PL:SplitBySection (ss secs / subs i e d typ pt idx s)
  (setq subs (mapcar '(lambda (x) nil) secs) i 0)
  (while (< i (sslength ss))
    (setq e (ssname ss i) d (entget e) typ (cdr (assoc 0 d)) pt nil)
    (cond
      ((member typ '("TEXT" "MTEXT")) (setq pt (PL:TextPos d)))
      ((= typ "HATCH") (setq pt (PL:HatchCenter e)))
    )
    (if (and pt (setq idx (PL:SecIndex (car pt) (cadr pt) secs)))
      (setq subs (PL:NthSet subs idx (cons e (nth idx subs))))
    )
    (setq i (1+ i))
  )
  subs
)

;; Phan lop tung mat cat theo Km rieng. Tra (rows temps regIdx) hoac nil neu khong co text Km
(defun PL:RunSections (doc ms ss regIdx / mssL fil secs subs k hs p rows temps hr saved0 sec refY t1)
  (setq secs (PL:Sections ss) *PL:DIMS* nil mssL (if secs (PL:AdLoadMss) nil))
  (if secs
    (progn
      (setq saved0 *PL:CFG* subs (PL:SplitBySection ss secs) k 0 *PL:SECS* secs)
      (prompt (strcat "\n[MCN] T\U+00ECm th\U+1EA5y " (itoa (length secs)) " m\U+1EB7t c\U+1EAFt (m\U+1ED7i c\U+1ECDc m\U+1ED9t Km)."))
      (foreach sec secs
        (setq *PL:CFG* saved0 *PL:SAND* nil *PL:SANDY* nil)
        ;; Chi dim PNT-FILL moi co dap: mat cat khong co dim nay thi bo qua
        (setq fil (PL:PntIntervals (cadr sec) (caddr sec)))
        (setq hs (if fil (PL:FillHatches (nth k subs)) nil))
        (gc)
        (setq p (if (= (PL:GetCfg "mcn_type") 0) (PL:FindMCN (car sec)) nil))
        (prompt (strcat "\n== Km " (rtos (car sec) 2 2) " m: "
                        (if p (nth 1 p) "ch\U+01B0a thu\U+1ED9c lo\U+1EA1i MCN, d\U+00F9ng th\U+00F4ng s\U+1ED1 h\U+1ED9p tho\U+1EA1i")
                        (cond (hs (strcat " - " (itoa (sslength hs)) " v\U+00F9ng \U+0111\U+1EAFp"))
                              (fil " - kh\U+00F4ng th\U+1EA5y v\U+00F9ng \U+0111\U+1EAFp")
                              (T " - b\U+1ECF qua: kh\U+00F4ng c\U+00F3 dim PNT-FILL"))))
        (if hs
          (progn
            (if p (progn (PL:ApplyProfile p) (setq *PL:SAND* (nth 6 p))))
            (setq *PL:CX* (cadr sec))
            (setq *PL:SEC* (list (cadr sec) (caddr sec)))
            (setq *PL:MSS* (PL:AdMss mssL (cadr sec) (caddr sec)))
            (setq t1 (getvar "MILLISECS"))
            (setq hr (PL:ProcessHatchSS doc ms hs regIdx))
            (prompt (strcat "\n   [Thoi gian] " (rtos (/ (- (getvar "MILLISECS") t1) 1000.0) 2 1) " s"))
            (setq *PL:CX* nil *PL:SEC* nil *PL:MSS* nil)
            (PL:CheckCivil (car sec))
            (setq rows (append rows (mapcar (quote (lambda (rw) (PL:RowWithKm rw (car sec) (nth 3 sec)))) (car hr))) temps (append (cadr hr) temps) regIdx (caddr hr))
            (if (and (null (car hr)) (= (PL:GetCfg "list_empty") 1))
              (setq rows (append rows (list (PL:EmptyRow (car sec) (nth 3 sec))))))
          )
          (if (= (PL:GetCfg "list_empty") 1)
            (setq rows (append rows (list (PL:EmptyRow (car sec) (nth 3 sec)))))
          )
        )
        (setq k (1+ k))
      )
      (setq *PL:CFG* saved0 *PL:SAND* nil *PL:SANDY* nil *PL:SECS* nil)
      (list rows temps regIdx)
    )
    nil
  )
)

;;; ----------------------------------------------------------------------------
;;; 8. HAM THUC THI CHINH & CAC LENH TAT
;;; ----------------------------------------------------------------------------
(defun PL:ClearOld (/ ss i n)
  ;; xoa cac thanh phan cu do tool tao (cac layer PL_*)
  (setq n 0 ss (ssget "_X" '((8 . "PL_DUONG_CHIA,PL_BOUNDARY,PL_HATCH,PL_TEXT,PL_BANG_THONG_KE") (410 . "Model"))))
  (if ss
    (progn
      (setq i 0)
      (while (< i (sslength ss))
        (if (not (vl-catch-all-error-p (vl-catch-all-apply 'entdel (list (ssname ss i)))))
          (setq n (1+ n)))
        (setq i (1+ i)))))
  (if (> n 0) (prompt (strcat "\n[Don dep] Da xoa " (itoa n) " doi tuong cu cua tool (layer PL_*).")))
  n
)

(defun PL:RunCore (/ sr hs hr doc ms ss i ent allRows res pt insPt sumArea prec txtH tempPlines regIdx last0 e *error*)
  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object)))
  (setq ms  (vla-get-ModelSpace doc))
  (setq regIdx 0)
  (setq *PL:CX* nil *PL:SEC* nil)

  (defun *error* (msg)
    (if (and msg (not (wcmatch (strcase msg) "*BREAK*,*CANCEL*,*EXIT*")))
      (prompt (strcat "\n[PhanLop Error]: " msg))
    )
    (foreach e tempPlines
      (if (and e (entget e)) (entdel e))
    )
    (setq tempPlines nil)
    (PL:EndSys doc)
    (princ)
  )

  (PL:BeginSys doc)

  (cond
   ((= (PL:GetCfg "sel_mode") 2)
    ;; Chon Hatch: sinh Polyline bien tu hatch (khong quet ban ve lon nhu -BOUNDARY)
    (prompt "\nCh\U+1ECDn c\U+00E1c Hatch (v\U+00F9ng \U+0111\U+1EAFp \U+0111\U+1EA5t) c\U+1EA7n ph\U+00E2n l\U+1EDBp: ")
    (setq ss (ssget '((0 . "HATCH,TEXT,MTEXT") (-4 . "<NOT") (8 . "PL_*") (-4 . "NOT>"))))
    (if ss (PL:ClearOld))
    (PL:McnFromSel ss)
    (setq ss (PL:FilterSS ss '("HATCH")))
    (if ss
      (progn
        (setq hr (PL:ProcessHatchSS doc ms ss regIdx))
        (setq allRows (append allRows (car hr)) tempPlines (append (cadr hr) tempPlines) regIdx (caddr hr))
      )
    )
   )
   ((= (PL:GetCfg "sel_mode") 0)
    (progn
      (prompt "\nCh\U+1ECDn c\U+00E1c Polyline k\U+00EDn / Hatch v\U+00F9ng \U+0111\U+1EAFp (qu\U+00E9t k\U+00E8m text Km v\U+00E0 b\U+1EA3ng di\U+1EC7n t\U+00EDch): ")
      (setq ss (ssget '((0 . "LWPOLYLINE,POLYLINE,HATCH,TEXT,MTEXT") (-4 . "<NOT") (8 . "PL_*") (-4 . "NOT>"))))
      (if ss (PL:ClearOld))
      (setq sr (if (member (PL:GetCfg "mcn_type") '(0 8)) (PL:RunSections doc ms ss regIdx) nil))
      (if sr
        (setq allRows (append allRows (car sr)) tempPlines (append (cadr sr) tempPlines) regIdx (caddr sr)
              hs nil ss nil)
        (progn
          (PL:McnFromSel ss)
          (setq hs (PL:FillHatches ss))
        )
      )
      (if hs
        (progn
          (prompt (strcat "\n[MCN] T\U+00ECm th\U+1EA5y " (itoa (sslength hs)) " v\U+00F9ng \U+0111\U+1EAFp (hatch) kh\U+1EDBp v\U+1EDBi b\U+1EA3ng di\U+1EC7n t\U+00EDch \U+0027S. \U+0110\U+1EAFp \U+0111\U+1EA5t\U+0027."))
          (setq hr (PL:ProcessHatchSS doc ms hs regIdx))
          (setq allRows (append allRows (car hr)) tempPlines (append (cadr hr) tempPlines) regIdx (caddr hr))
        )
        (progn
          (setq ss (PL:FilterSS ss '("LWPOLYLINE" "POLYLINE")))
          (if ss
            (progn
              (setq i 0)
              (while (< i (sslength ss))
                (setq ent (ssname ss i))
                (setq regIdx (1+ regIdx))
                (setq res (PL:ProcessPolyline doc ms ent regIdx))
                (if res (setq allRows (append allRows res)))
                (setq i (1+ i))
              )
            )
          )
        )
      )
    )
   )
   (T
    (progn
      (PL:McnFromSel nil)
      (PL:ClearOld)
      ;; Che do Pick diem tao Boundary (tat Island detection de tranh lay bien lo)
      (while (setq pt (getpoint "\nPick \U+0111i\U+1EC3m b\U+00EAn trong v\U+00F9ng k\U+00EDn (Enter \U+0111\U+1EC3 k\U+1EBFt th\U+00FAc): "))
        (setq ent (entlast))
        (command "._-BOUNDARY" "_A" "_I" "_N" "" "_O" "_P" "" pt "") ; "" = chap nhan ray casting mac dinh (AutoCAD moi)
        (if (and (entlast) (not (equal ent (entlast))))
          (progn
            (setq tempPlines (cons (entlast) tempPlines))
            (setq regIdx (1+ regIdx))
            (setq res (PL:ProcessPolyline doc ms (entlast) regIdx))
            (if res (setq allRows (append allRows res)))
          )
          (prompt "\nKh\U+00F4ng t\U+00ECm th\U+1EA5y v\U+00F9ng k\U+00EDn t\U+1EA1i \U+0111i\U+1EC3m \U+0111\U+00E3 ch\U+1ECDn!")
        )
      )
    )
   )
  )

  ;; Xoa polyline Boundary tam sinh ra o che do Pick diem
  (foreach e tempPlines
    (if (and e (entget e)) (entdel e))
  )
  (setq tempPlines nil)

  (if allRows
    (progn
      (setq prec (PL:GetCfg "prec"))
      (setq txtH (PL:GetCfg "txt_h"))
      (setq allRows (PL:SortByKm (PL:FilterSide allRows (PL:GetCfg "out_side"))))
      (setq sumArea 0.0)
      (foreach r allRows (setq sumArea (+ sumArea (nth 6 r))))
      (prompt (strcat "\n==> Ho\U+00E0n th\U+00E0nh! T\U+1ED5ng s\U+1ED1 l\U+1EDBp: " (itoa (length allRows))
                      " | T\U+1ED5ng di\U+1EC7n t\U+00EDch: " (rtos sumArea 2 prec) " m\U+00B2."))

      (if (= (PL:GetCfg "out_table") 1)
        (progn
          ;; Khoi phuc OSMODE de nguoi dung bat diem khi dat bang
          (if *PL:OLD_OSMODE* (setvar "OSMODE" *PL:OLD_OSMODE*))
          (setq insPt (getpoint "\nCh\U+1ECDn \U+0111i\U+1EC3m \U+0111\U+1EB7t b\U+1EA3ng th\U+1ED1ng k\U+00EA (Enter \U+0111\U+1EC3 b\U+1ECF qua): "))
          (setvar "OSMODE" 0)
          (if insPt (PL:InsertCADTable doc ms insPt allRows prec txtH))
        )
      )

      (if (= (PL:GetCfg "out_csv") 1)
        (PL:ExportCSV allRows prec)
      )
    )
    (prompt "\nKh\U+00F4ng c\U+00F3 d\U+1EEF li\U+1EC7u n\U+00E0o \U+0111\U+01B0\U+1EE3c ph\U+00E2n l\U+1EDBp.")
  )

  (PL:EndSys doc)
  (princ)
)

;;; ----------------------------------------------------------------------------
;;; 8. MCN DIEN HINH THEO LY TRINH (lenh PLMCN)
;;;    Nguon: MCN_DienHinh.md. Khoang ly trinh tinh bang met (Km5+173.31 = 5173.31).
;;;    Muc (ma ten uu-tien khoang h-lop tong-K98 co-cat ghi-chu)
;;;    Uu tien cao hon thang khi hai khoang chong nhau (Sieu cao > loai thuong).
;;; ----------------------------------------------------------------------------
(setq *PL:SAND* nil *PL:SANDY* nil *PL:SANDH* nil *PL:CURSAND* nil)

(setq PL:MCN-TABLE
  '(
    ("1"   "Lo\U+1EA1i 1 (Hbv<=15cm)"            1 ((5173.31 7160.0) (7400.0 9640.0)) 0.2 0.2 nil "")
    ("2"   "Lo\U+1EA1i 2 (Hbv=15~65cm, \U+0111\U+1EA7u c\U+1EA7u)" 1 ((7160.0 7200.0) (7340.0 7400.0))   0.2 0.2 nil "")
    ("3"   "Lo\U+1EA1i 3 (n\U+1EC1n \U+0111\U+1EA5t y\U+1EBFu, c\U+00E1t K90)"  1 ((7214.06 7255.06))                 0.2 0.2 T   "")
    ("4"   "Lo\U+1EA1i 4 (Hbv>65cm, \U+0111\U+1EA7u c\U+1EA7u)"     1 ((7200.0 7214.06) (7280.76 7340.0)) 0.2 0.2 nil "")
    ("5"   "Lo\U+1EA1i 5 (Hbv tr\U+00E1i>65, ph\U+1EA3i<=65)" 1 ((9640.0 10099.48))                 0.2 0.2 nil "")
    ("SC1" "Si\U+00EAu cao lo\U+1EA1i 1"                2 ((7782.40 7920.63) (8621.33 8789.72)) 0.2 0.2 nil "")
    ("SC2" "Si\U+00EAu cao lo\U+1EA1i 2"                2 ((9775.93 10053.47))               0.2 0.2 nil "")
  )
)

;; "7+255.06", "Km7+255,06", "7255.06" -> met
(defun PL:ParseKm (s / p a)
  (setq s (vl-string-translate "," "." (vl-string-trim " " s)))
  (while (and (> (strlen s) 0) (not (wcmatch (substr s 1 1) "#,.")))
    (setq s (substr s 2))
  )
  (if (setq p (vl-string-search "+" s))
    (+ (* 1000.0 (atof (substr s 1 p))) (atof (substr s (+ p 2))))
    (progn
      (setq a (atof s))
      (if (< a 100.0) (* 1000.0 a) a)
    )
  )
)

(defun PL:McnOffList (/ s r pos)
  ;; Danh sach ma MCN bi tat: bien moi truong PL_MCN_OFF, vd "3,SC2" (xem lenh PLMCNOFF)
  (setq s (getenv "PL_MCN_OFF"))
  (while (and s (/= s ""))
    (if (setq pos (vl-string-search "," s))
      (setq r (cons (strcase (vl-string-trim " " (substr s 1 pos))) r) s (substr s (+ pos 2)))
      (setq r (cons (strcase (vl-string-trim " " s)) r) s nil)))
  r
)

(defun PL:McnOn (p)
  (not (member (strcase (car p)) (PL:McnOffList)))
)

(defun C:PLMCNOFF (/ s)
  (prompt (strcat "\nCac loai MCN: " (apply 'strcat (mapcar '(lambda (p) (strcat (car p) " ")) PL:MCN-TABLE))))
  (prompt (strcat "\nDang tat: " (if (getenv "PL_MCN_OFF") (getenv "PL_MCN_OFF") "(khong)")))
  (setq s (getstring T "\nNhap ma cac loai can TAT, cach nhau dau phay (vd 3,SC2); '-' de bat lai tat ca; Enter de giu nguyen: "))
  (cond
    ((= s "-") (setenv "PL_MCN_OFF" "") (prompt "\nDa bat lai tat ca loai MCN."))
    ((/= s "") (setenv "PL_MCN_OFF" (vl-string-translate " " "" s)) (prompt (strcat "\nDa tat: " s))))
  (princ)
)

(defun PL:FindMCN (m / best p r)
  (foreach p PL:MCN-TABLE
    (foreach r (if (PL:McnOn p) (nth 3 p) nil)
      (if (and (>= m (- (car r) 1e-6)) (<= m (+ (cadr r) 1e-6))
               (or (null best) (> (nth 2 p) (nth 2 best))))
        (setq best p)
      )
    )
  )
  best
)

(defun C:PLMCN (/ s m p id)
  (if (null *PL:CFG*) (PL:LoadConfigFromEnv))
  (setq s (getstring T "\nNh\U+1EADp l\U+00FD tr\U+00ECnh (vd 7+255.06) ho\U+1EB7c Enter \U+0111\U+1EC3 nh\U+1EADp m\U+00E3 lo\U+1EA1i: "))
  (cond
    ((/= s "")
      (setq m (PL:ParseKm s))
      (setq p (PL:FindMCN m))
      (if (null p)
        (prompt (strcat "\nL\U+00FD tr\U+00ECnh " (rtos m 2 2) " m ch\U+01B0a thu\U+1ED9c lo\U+1EA1i MCN n\U+00E0o (c\U+00F3 th\U+1EC3 l\U+00E0 c\U+1EA7u). Ki\U+1EC3m tra b\U+1EA3ng PL:MCN-TABLE."))
      )
    )
    (T
      (setq id (getstring "\nM\U+00E3 lo\U+1EA1i (1,2,3,4,5,SC1,SC2): "))
      (setq p (assoc (strcase id) PL:MCN-TABLE))
      (if (null p) (prompt "\nM\U+00E3 lo\U+1EA1i kh\U+00F4ng h\U+1EE3p l\U+1EC7."))
    )
  )
  (if p
    (progn
      (prompt (strcat "\n==> \U+00C1p d\U+1EE5ng MCN: " (nth 1 p)))
      (if (/= (nth 7 p) "") (prompt (strcat "\n[L\U+01B0u \U+00FD] " (nth 7 p))))
      (PL:SetCfg "mode_k" 1)
      (PL:SetCfg "h_k95" (nth 4 p))
      (PL:SetCfg "h_k98" 0.2)
      (PL:SetCfg "total_k98" (nth 5 p))
      (PL:SetCfg "mcn_type" (1+ (vl-position p PL:MCN-TABLE)))
      (prompt (strcat "\n    L\U+1EDBp \U+0111\U+1EAFp " (rtos (nth 4 p) 2 2) " m, K98 tr\U+00EAn c\U+00F9ng " (rtos (nth 5 p) 2 2) " m"
                      (if *PL:SAND* ", ph\U+1EA7n d\U+01B0\U+1EDBi l\U+00E0 c\U+00E1t K90 (s\U+1EBD h\U+1ECFi cao \U+0111\U+1ED9 ranh gi\U+1EDBi c\U+00E1t)" "")))
      (prompt "\n    V\U+00F9ng \U+0111\U+1EAFp ph\U+1EA3i k\U+1EBFt th\U+00FAc t\U+1EA1i \U+0111\U+00E1y l\U+1EDBp s\U+1ECFi \U+0111\U+1ECF (polyline BK-TN-TK).")
      (if (PL:ShowDialog)
        (PL:RunCore)
        nil
      )
      (setq *PL:SAND* nil *PL:SANDY* nil)
    )
  )
  (princ)
)

(defun C:PHANLOP ()
  (if (PL:ShowDialog)
    (PL:RunCore)
  )
  (princ)
)

(defun C:PLP () (C:PHANLOP))

(defun C:PLQ ()
  (prompt "\n[PLQ] Ch\U+1EA1y nhanh ph\U+00E2n l\U+1EDBp theo c\U+1EA5u h\U+00ECnh g\U+1EA7n nh\U+1EA5t...")
  (PL:RunCore)
  (princ)
)

(defun C:PLRELOAD (/ f)
  ;; Nap lai PhanLop.lsp ngay trong phien (khong can khoi dong lai AutoCAD).
  ;; Uu tien ban da cai: findfile theo ten co the gap file cu nam canh ban ve.
  (setq f (cond ((findfile (strcat (getenv "APPDATA") "\\Autodesk\\ApplicationPlugins\\PhanLop.bundle\\Contents\\PhanLop.lsp")))
                ((findfile "PhanLop.lsp"))))
  (if f (load f) (prompt "\nKh\U+00F4ng t\U+00ECm th\U+1EA5y PhanLop.lsp"))
  (princ)
)

(defun C:PLRESET ()
  (setq *PL:CFG* (PL:DefaultConfig))
  (PL:SaveConfigToEnv)
  (prompt "\n\U+0110\U+00E3 kh\U+00F4i ph\U+1EE5c c\U+1EA5u h\U+00ECnh m\U+1EB7c \U+0111\U+1ECBnh cho Lisp Ph\U+00E2n L\U+1EDBp.")
  (princ)
)

;;; ----------------------------------------------------------------------------
;;; 9. PHAM VI VET HUU CO (lenh PLHUUCO)
;;;    Quet nhieu mat cat cung luc: moi hatch vet huu co -> cach tim + cao do tai bien trai/phai.
;;;    Khoang cach (m) am = ben trai tim, duong = ben phai. Cao do tinh theo text MSS cua mat cat.
;;; ----------------------------------------------------------------------------
(defun PL:LoopsArea (loops / tot pts n i p q a2)
  ;; tong dien tich cac vong (shoelace); 0 = hatch rong
  (setq tot 0.0)
  (foreach pts loops
    (setq n (length pts) i 0 a2 0.0)
    (while (< i n)
      (setq p (nth i pts) q (nth (rem (1+ i) n) pts))
      (setq a2 (+ a2 (- (* (car p) (cadr q)) (* (car q) (cadr p)))))
      (setq i (1+ i)))
    (setq tot (+ tot (abs (/ a2 2.0)))))
  tot
)

(defun PL:HcBetter (a b)
  ;; a 'tot hon' b: cao hon (mac dinh) hoac thap hon (*PL:HCLOW* = lay canh duoi hatch)
  (if *PL:HCLOW* (< a b) (> a b))
)

(defun PL:HuuCoExtent (loops / pts p xmin xmax tol yl yr)
  ;; (xmin xmax y-tren-tai-bien-trai y-tren-tai-bien-phai) cua cac vong bien
  (setq pts (apply 'append loops))
  (setq xmin (apply 'min (mapcar 'car pts)) xmax (apply 'max (mapcar 'car pts)))
  (setq tol 1e-6)
  ;; diem ngoai cung (x nho nhat / lon nhat); neu nhieu diem cung x thi lay diem cao hon
  (foreach p pts
    (if (<= (car p) (+ xmin tol)) (if (or (null yl) (PL:HcBetter (cadr p) yl)) (setq yl (cadr p))))
    (if (>= (car p) (- xmax tol)) (if (or (null yr) (PL:HcBetter (cadr p) yr)) (setq yr (cadr p))))
  )
  (list xmin xmax yl yr)
)

(defun PL:HuuCoYAt (loops x / best pts n i p q y)
  ;; Y cao nhat cua bien tai duong thang dung X = x (tim); nil neu bien khong cat
  (foreach pts loops
    (setq n (length pts) i 0)
    (while (< i n)
      (setq p (nth i pts) q (nth (rem (1+ i) n) pts))
      (cond
        ((and (< (abs (- (car p) (car q))) 1e-9) (< (abs (- (car p) x)) 1e-6))
          (setq y (if *PL:HCLOW* (min (cadr p) (cadr q)) (max (cadr p) (cadr q)))))
        ((and (/= (car p) (car q)) (<= (min (car p) (car q)) x) (>= (max (car p) (car q)) x))
          (setq y (+ (cadr p) (* (- (cadr q) (cadr p)) (/ (- x (car p)) (- (car q) (car p)))))))
        (T (setq y nil)))
      (if (and y (or (null best) (PL:HcBetter y best))) (setq best y))
      (setq i (1+ i))))
  best
)

;; Khoang X can tinh cua 1 hatch: pat = nil -> tron be rong hatch (vet huu co), nguoc lai -> cac dim layer pat cua mat cat
(defun PL:HuuCoSpans (loops kx ky pat / xs)
  (if pat
    (PL:DimIntervals kx ky pat)
    (progn
      (setq xs (mapcar 'car (apply 'append loops)))
      (list (list (apply 'min xs) (apply 'max xs)))))
)

(defun PL:HuuCoClip (loops xa xb / xs a b)
  ;; Phan hatch nam trong khoang dim xa..xb: (x-trai x-phai y-tai-trai y-tai-phai); nil neu khong giao.
  ;; Dau khoang roi vao cho hatch bi dut thi lui vao dinh hatch gan nhat ben trong khoang
  (setq xs (mapcar 'car (apply 'append loops))
        a (max xa (apply 'min xs)) b (min xb (apply 'max xs)))
  (if (and (> (- b a) 1e-3) (null (PL:HuuCoYAt loops a)))
    (setq a (if (setq xs (vl-remove-if-not '(lambda (x) (and (> x a) (< x b))) xs)) (apply 'min xs) b)
          xs (mapcar 'car (apply 'append loops))))
  (if (and (> (- b a) 1e-3) (null (PL:HuuCoYAt loops b)))
    (setq b (if (setq xs (vl-remove-if-not '(lambda (x) (and (> x a) (< x b))) xs)) (apply 'max xs) a)))
  (if (> (- b a) 1e-3) (list a b (PL:HuuCoYAt loops a) (PL:HuuCoYAt loops b)))
)

(defun PL:HuuCoNear (loops cx sg / best p pts)
  ;; dinh gan tim nhat o ben sg (-1 trai / +1 phai): x gan cx nhat, cung x thi lay diem cao hon. nil neu khong co
  (foreach pts loops
    (foreach p pts
      (if (if (< sg 0) (<= (car p) (+ cx 1e-6)) (>= (car p) (- cx 1e-6)))
        (if (or (null best)
                (if (< sg 0) (> (car p) (+ (car best) 1e-6)) (< (car p) (- (car best) 1e-6)))
                (and (< (abs (- (car p) (car best))) 1e-6) (PL:HcBetter (cadr p) (cadr best))))
          (setq best p)))))
  best
)

(defun PL:HuuCoElev (mss y us)
  (if mss (+ (cadr mss) (/ (- y (car mss)) us)) nil)
)

;; row = (km coc ben dGan caoDoGan dXa caoDoXa); ben = "Trai"/"Phai" (co dau)
(defun PL:HuuCoCells (row prec)
  (list (PL:FmtKm (car row)) (cadr row) (nth 2 row)
        (PL:NumStr (nth 3 row) prec) (PL:NumStr (nth 4 row) prec)
        (PL:NumStr (nth 5 row) prec) (PL:NumStr (nth 6 row) prec)
        (if (and (nth 5 row) (nth 3 row)) (PL:NumStr (- (nth 5 row) (nth 3 row)) prec) ""))
)

(defun PL:HuuCoHeader ()
  (list "STT" "Km" "T\U+00EAn c\U+1ECDc" "B\U+00EAn"
        "C\U+00E1ch tim g\U+1EA7n (m)" "Cao \U+0111\U+1ED9 bi\U+00EAn g\U+1EA7n (m)"
        "C\U+00E1ch tim xa (m)" "Cao \U+0111\U+1ED9 bi\U+00EAn xa (m)"
        "B\U+1EC1 r\U+1ED9ng (m)")
)

(defun PL:HuuCoTable (doc ms pt rows prec txtH / lyr tbl nCols nRows c r stt row s)
  (setq lyr (PL:EnsureLayer doc "PL_BANG_HUUCO" 7))
  (setq nCols 9 nRows (+ (length rows) 2))
  (setq tbl (vl-catch-all-apply 'vla-AddTable (list ms (vlax-3d-point pt) nRows nCols (* txtH 1.8) (* txtH 12.0))))
  (if (vl-catch-all-error-p tbl)
    (prompt "\n[L\U+1ED7i] Kh\U+00F4ng th\U+1EC3 t\U+1EA1o AutoCAD Table.")
    (progn
      (vla-put-Layer tbl lyr)
      (vla-put-RegenerateTableSuppressed tbl :vlax-true)
      (setq c 0)
      (foreach w '(6.0 12.0 10.0 7.0 16.0 18.0 16.0 18.0 13.0) (vla-SetColumnWidth tbl c (* txtH w)) (setq c (1+ c)))
      (vl-catch-all-apply 'vla-put-HorzCellMargin (list tbl (* txtH 0.25)))
      (vl-catch-all-apply 'vla-put-VertCellMargin (list tbl (* txtH 0.25)))
      (setq r 0)
      (repeat nRows (vl-catch-all-apply 'vla-SetRowHeight (list tbl r (* txtH 1.8))) (setq r (1+ r)))
      (vla-SetText tbl 0 0 (strcat *PL:HCTITLE* (PL:KmRangeStr (mapcar '(lambda (x) (list nil nil nil nil nil nil nil (car x))) rows))))
      (vla-SetCellTextHeight tbl 0 0 txtH)
      (setq c 0)
      (foreach s (PL:HuuCoHeader)
        (vla-SetText tbl 1 c s) (vla-SetCellTextHeight tbl 1 c txtH) (vla-SetCellAlignment tbl 1 c acMiddleCenter)
        (setq c (1+ c)))
      (setq r 2 stt 1)
      (foreach row rows
        (vla-SetText tbl r 0 (itoa stt)) (vla-SetCellTextHeight tbl r 0 txtH) (vla-SetCellAlignment tbl r 0 acMiddleCenter)
        (setq c 1)
        (foreach s (PL:HuuCoCells row prec)
          (vla-SetText tbl r c s) (vla-SetCellTextHeight tbl r c txtH) (vla-SetCellAlignment tbl r c acMiddleCenter)
          (setq c (1+ c)))
        (setq stt (1+ stt) r (1+ r)))
      (vla-put-RegenerateTableSuppressed tbl :vlax-false)
      (vla-Update tbl)
    )
  )
)

(defun PL:HuuCoCsvName (rows / kms lo hi)
  ;; ThongKe_<VetHuuCo|DaoNenDuong>[_KmA_KmB].csv - them khoang Km de khong trung ten file
  (setq kms (vl-remove-if-not 'numberp (mapcar 'car rows)))
  (strcat "ThongKe_" *PL:HCFILE*
          (if kms
            (progn
              (setq lo (apply 'min kms) hi (apply 'max kms))
              (if (< (- hi lo) 0.005)
                (strcat "_Km" (PL:FmtKm lo))
                (strcat "_Km" (PL:FmtKm lo) "_Km" (PL:FmtKm hi))))
            "")
          ".csv"))

(defun PL:HuuCoCsv (rows prec / path lines stt row f ln)
  (setq path (getfiled (strcat "L\U+01B0u CSV ph\U+1EA1m vi " *PL:HCNAME*) (strcat (getvar "DWGPREFIX") (PL:HuuCoCsvName rows)) "csv" 1))
  (if path
    (progn
      (setq lines (list "sep=," (PL:JoinComma (PL:HuuCoHeader))) stt 1)
      (foreach row rows
        (setq lines (append lines (list (strcat (itoa stt) "," (PL:JoinComma (PL:HuuCoCells row prec))))) stt (1+ stt)))
      (if (PL:WriteUtf8 path lines)
        (prompt (strcat "\n\U+0110\U+00E3 xu\U+1EA5t CSV: " path))
        (if (setq f (open path "w"))
          (progn (foreach ln lines (write-line ln f)) (close f) (prompt (strcat "\n\U+0110\U+00E3 xu\U+1EA5t CSV: " path)))
          (alert "Kh\U+00F4ng th\U+1EC3 ghi file CSV (c\U+00F3 th\U+1EC3 \U+0111ang m\U+1EDF trong Excel)!")))
    )
  )
)

;; Hop thoai PLHUUCO (dialog huuco_dlg trong PhanLop.dcl; thieu file -> tao DCL tam)
(defun PL:WriteHuuCoDCL (path / lines)
  (setq lines
    '("huuco_dlg : dialog {"
      "  label = \"PH\U+1EA0M VI THEO M\U+1EB6T C\U+1EAET\";"
      "  : boxed_column {"
      "    label = \"T\U+00F9y ch\U+1ECDn\";"
      "    : toggle { key = \"hc_all\"; label = \"Li\U+1EC7t k\U+00EA c\U+1EA3 c\U+1ECDc kh\U+00F4ng c\U+00F3 hatch\"; }"
      "    : toggle { key = \"hc_table\"; label = \"Ch\U+00E8n b\U+1EA3ng th\U+1ED1ng k\U+00EA CAD\"; }"
      "    : toggle { key = \"hc_csv\"; label = \"Xu\U+1EA5t file CSV/Excel\"; }"
      "    : edit_box { key = \"prec\"; label = \"S\U+1ED1 ch\U+1EEF s\U+1ED1 th\U+1EADp ph\U+00E2n:\"; edit_width = 6; }"
      "    : edit_box { key = \"txt_h\"; label = \"Chi\U+1EC1u cao ch\U+1EEF b\U+1EA3ng:\"; edit_width = 8; }"
      "  }"
      "  : boxed_column {"
      "    label = \"Quy t\U+1EAFc nh\U+1EADn hatch\";"
      "    : toggle { key = \"r_pat_on\"; label = \"Theo ki\U+1EC3u hatch\"; }"
      "    : toggle { key = \"r_col_on\"; label = \"Theo m\U+00E0u\"; }"
      "    : toggle { key = \"r_lay_on\"; label = \"Theo layer\"; }"
      "    : text { key = \"rule_txt\"; width = 46; }"
      "    : button { key = \"pick_sample\"; label = \"Ch\U+1ECDn hatch m\U+1EABu...\"; width = 22; }"
      "  }"
      "  spacer;"
      "  : row { fixed_width = true; alignment = centered;"
      "    : button { key = \"accept\"; label = \"  TI\U+1EBEP T\U+1EE4C (OK)  \"; is_default = true; width = 18; }"
      "    : button { key = \"cancel\"; label = \"H\U+1EE7y b\U+1ECF\"; is_cancel = true; width = 12; }"
      "  }"
      "}"))
  (PL:WriteUtf8 path lines)
)

(defun PL:ShowHuuCoDialog (/ dclPath dclId res prec txth go)
  (setq go T)
  (while go
    (setq go nil dclPath (findfile "PhanLop.dcl"))
    (setq dclId (if dclPath (load_dialog dclPath) -1))
    (if (or (< dclId 0) (not (new_dialog "huuco_dlg" dclId)))
      (progn
        (if (>= dclId 0) (unload_dialog dclId))
        (setq dclPath (strcat (getvar "TEMPPREFIX") "PhanLop_huuco.dcl"))
        (PL:WriteHuuCoDCL dclPath)
        (setq dclId (load_dialog dclPath))
        (if (not (new_dialog "huuco_dlg" dclId))
          (progn (alert "Kh\U+00F4ng th\U+1EC3 m\U+1EDF h\U+1ED9p tho\U+1EA1i V\U+00E9t h\U+1EEFu c\U+01A1!") (setq dclId nil)))))
    (if (null dclId)
      (setq res 0)
      (progn
        (set_tile "hc_all"   (itoa (PL:GetCfg "hc_all")))
        (set_tile "hc_table" (itoa (PL:GetCfg "hc_table")))
        (set_tile "hc_csv"   (itoa (PL:GetCfg "hc_csv")))
        (set_tile "prec"     (itoa (PL:GetCfg "prec")))
        (set_tile "txt_h"    (rtos (PL:GetCfg "txt_h") 2 4))
        (set_tile "r_pat_on" (itoa (PL:RC "pat_on")))
        (set_tile "r_col_on" (itoa (PL:RC "col_on")))
        (set_tile "r_lay_on" (itoa (PL:RC "lay_on")))
        (set_tile "rule_txt" (strcat "M\U+1EABu: " (PL:RC "pat") " | " (PL:ColorKeyText (PL:RC "col")) " | layer " (if (= (PL:RC "lay") "") "-" (PL:RC "lay"))))
        (setq *PL:SAVEDLG*
          (strcat "(PL:SetCfg \"hc_all\" (atoi (get_tile \"hc_all\")))"
                  "(PL:SetCfg \"hc_table\" (atoi (get_tile \"hc_table\")))"
                  "(PL:SetCfg \"hc_csv\" (atoi (get_tile \"hc_csv\")))"
                  "(PL:RS \"pat_on\" (atoi (get_tile \"r_pat_on\")))"
                  "(PL:RS \"col_on\" (atoi (get_tile \"r_col_on\")))"
                  "(PL:RS \"lay_on\" (atoi (get_tile \"r_lay_on\")))"
                  "(setq prec (atoi (get_tile \"prec\")) txth (atof (get_tile \"txt_h\")))"
                  "(PL:SetCfg \"prec\" (max 0 (min 6 prec)))"
                  "(PL:SetCfg \"txt_h\" (if (> txth 0.0) txth 0.2))"
                  "(PL:SaveConfigToEnv)"))
        (action_tile "accept" (strcat *PL:SAVEDLG* "(done_dialog 1)"))
        (action_tile "pick_sample" (strcat *PL:SAVEDLG* "(done_dialog 2)"))
        (action_tile "cancel" "(done_dialog 0)")
        (setq res (start_dialog))
        (unload_dialog dclId)
        (if (= res 2) (progn (PL:PickHatchSample) (setq go T))))))
  (= res 1))

(defun C:PLHUUCO ()
  (setq *PL:HCLOW* nil *PL:HCRULE* "r1_" *PL:HCDIM* nil *PL:HCFILE* "VetHuuCo"
        *PL:HCNAME* "v\U+00E9t h\U+1EEFu c\U+01A1"
        *PL:HCTITLE* "B\U+1EA2NG TH\U+1ED0NG K\U+00CA PH\U+1EA0M VI V\U+00C9T H\U+1EEEU C\U+01A0 - ")
  (PL:HuuCoRun)
)

(defun C:PLDAONEN ()
  (setq *PL:HCLOW* T *PL:HCRULE* "r2_" *PL:HCDIM* "PNT-CUT*" *PL:HCFILE* "DaoNenDuong"
        *PL:HCNAME* "\U+0111\U+00E0o n\U+1EC1n \U+0111\U+01B0\U+1EDDng"
        *PL:HCTITLE* "B\U+1EA2NG TH\U+1ED0NG K\U+00CA PH\U+1EA0M VI \U+0110\U+00C0O N\U+1EC0N \U+0110\U+01AF\U+1EDCNG - ")
  (PL:HuuCoRun)
)

;; ---- Quy tac nhan hatch: kieu + mau + layer (moi tieu chi bat/tat) ----
(defun PL:RC (k) (PL:GetCfg (strcat *PL:HCRULE* k)))
(defun PL:RS (k v) (PL:SetCfg (strcat *PL:HCRULE* k) v))

(defun PL:EntColorKey (e / d c ld)
  ;; mau thuc cua doi tuong: "RGB:n" (true color) | "ACI:n" | "ByBlock"; ByLayer -> mau cua layer
  (setq d (entget e))
  (cond
    ((assoc 420 d) (strcat "RGB:" (itoa (cdr (assoc 420 d)))))
    (T
      (setq c (if (assoc 62 d) (cdr (assoc 62 d)) 256))
      (cond
        ((= c 256)
          (setq ld (tblsearch "LAYER" (cdr (assoc 8 d))))
          (cond
            ((and ld (assoc 420 ld)) (strcat "RGB:" (itoa (cdr (assoc 420 ld)))))
            (ld (strcat "ACI:" (itoa (abs (cdr (assoc 62 ld))))))
            (T "ACI:7")))
        ((= c 0) "ByBlock")
        (T (strcat "ACI:" (itoa (abs c))))))))

(defun PL:ColorKeyText (k)
  (cond ((= k "") "?") ((wcmatch k "ACI:*") (strcat "m\U+00E0u " (substr k 5))) ((wcmatch k "RGB:*") (strcat "true color " (substr k 5))) (T k)))

(defun PL:RuleText (/ l)
  (setq l nil)
  (if (= (PL:RC "pat_on") 1) (setq l (cons (strcat "ki\U+1EC3u " (PL:RC "pat")) l)))
  (if (= (PL:RC "col_on") 1) (setq l (cons (PL:ColorKeyText (PL:RC "col")) l)))
  (if (= (PL:RC "lay_on") 1) (setq l (cons (strcat "layer " (PL:RC "lay")) l)))
  (if l
    (PL:JoinWith (reverse l) " + ")
    "m\U+1ECDi hatch (kh\U+00F4ng l\U+1ECDc)")
)

(defun PL:JoinWith (lst sep / out x)
  (setq out "")
  (foreach x lst (setq out (if (= out "") x (strcat out sep x))))
  out
)

(defun PL:HatchMatches (e / d)
  (setq d (entget e))
  (and (or (/= (PL:RC "pat_on") 1) (= (strcase (cdr (assoc 2 d))) (strcase (PL:RC "pat"))))
       (or (/= (PL:RC "lay_on") 1) (= (strcase (cdr (assoc 8 d))) (strcase (PL:RC "lay"))))
       (or (/= (PL:RC "col_on") 1) (= (PL:EntColorKey e) (PL:RC "col")))))

(defun PL:FilterHatchSS (ss / out e i)
  (setq out (ssadd) i 0)
  (repeat (sslength ss)
    (setq e (ssname ss i) i (1+ i))
    (if (PL:HatchMatches e) (ssadd e out)))
  (if (> (sslength out) 0) out nil)
)

(defun PL:PickHatchSample (/ r e d)
  (setq r (entsel "\nCh\U+1ECDn hatch m\U+1EABu: "))
  (cond
    ((null r) nil)
    ((/= (cdr (assoc 0 (setq d (entget (car r))))) "HATCH") (alert "\U+0110\U+1ED1i t\U+01B0\U+1EE3ng \U+0111\U+00E3 ch\U+1ECDn kh\U+00F4ng ph\U+1EA3i Hatch!") nil)
    (T
      (PL:RS "pat" (cdr (assoc 2 d)))
      (PL:RS "col" (PL:EntColorKey (car r)))
      (PL:RS "lay" (cdr (assoc 8 d)))
      (PL:RS "pat_on" 1) (PL:RS "col_on" 1) (PL:RS "lay_on" 1)
      (PL:SaveConfigToEnv)
      T)))

(defun PL:HuuCoMerge (rows / out r k hit n f)
  ;; Gop cac hatch cung mat cat + cung ben thanh 1 dong: gan = gan tim nhat, xa = xa tim nhat
  (foreach r rows
    (if (and (nth 3 r) (nth 5 r))
      (progn
        (setq k (list (car r) (cadr r) (nth 2 r)) hit nil)
        (foreach o out
          (if (and (null hit) (nth 3 o) (equal (list (car o) (cadr o) (nth 2 o)) k)) (setq hit o)))
        (if hit
          (progn
            (setq n (if (< (nth 3 r) (nth 3 hit)) (list (nth 3 r) (nth 4 r)) (list (nth 3 hit) (nth 4 hit)))
                  f (if (> (nth 5 r) (nth 5 hit)) (list (nth 5 r) (nth 6 r)) (list (nth 5 hit) (nth 6 hit))))
            (setq out (subst (list (car hit) (cadr hit) (nth 2 hit) (car n) (cadr n) (car f) (cadr f)) hit out)))
          (setq out (cons r out))))
      (setq out (cons r out))))
  (reverse out)
)

(defun PL:HuuCoRun (/ hit mssL doc ms ss lst e ctr secs idx sec us cache mss loops ext rows prec txtH insPt kw
                    x1 x2 y1 y2 skip cx dL dR eL eR yc pL pR nL nR used kwAll i *error*)
  (vl-load-com)
  (if (null *PL:CFG*) (PL:LoadConfigFromEnv))
  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object)) ms (vla-get-ModelSpace doc))
  (defun *error* (msg)
    (if (and msg (not (wcmatch (strcase msg) "*BREAK*,*CANCEL*,*EXIT*")))
      (prompt (strcat "\n[PL Error]: " msg)))
    (PL:EndSys doc)
    (princ))
  (if (PL:ShowHuuCoDialog)
    (progn
      (prompt (strcat "\nCh\U+1ECDn c\U+00E1c hatch " *PL:HCNAME* " [" (PL:RuleText) "] (nhi\U+1EC1u m\U+1EB7t c\U+1EAFt c\U+00F9ng l\U+00FAc): "))
      (setq ss (ssget '((0 . "HATCH") (-4 . "<NOT") (8 . "PL_*") (-4 . "NOT>"))))
      (if ss
        (progn
          (setq ss (PL:FilterHatchSS ss))
          (if (null ss) (prompt "\nKh\U+00F4ng c\U+00F3 hatch n\U+00E0o kh\U+1EDBp quy t\U+1EAFc."))))))
  (if ss
    (progn
      (PL:BeginSys doc)
      (setq us (PL:US) lst (PL:SSToList ss))
      ;; cua so chua text Km cua cac mat cat chua hatch
      (foreach e lst
        (if (setq ctr (PL:HatchCenter e))
          (setq x1 (if x1 (min x1 (car ctr)) (car ctr)) x2 (if x2 (max x2 (car ctr)) (car ctr))
                y1 (if y1 (min y1 (cadr ctr)) (cadr ctr)) y2 (if y2 (max y2 (cadr ctr)) (cadr ctr)))))
      (setq secs (if x1
                   (PL:Sections (ssget "_C" (list (- x1 (* 45.0 us)) (- y1 (* 60.0 us))) (list (+ x2 (* 45.0 us)) (+ y2 (* 60.0 us))) '((0 . "TEXT,MTEXT"))))
                   nil))
      (if (null secs)
        (prompt "\nKh\U+00F4ng t\U+00ECm th\U+1EA5y text Km c\U+1EE7a m\U+1EB7t c\U+1EAFt quanh c\U+00E1c hatch \U+0111\U+00E3 ch\U+1ECDn.")
        (progn
          (prompt (strcat "\nT\U+00ECm th\U+1EA5y " (itoa (length secs)) " m\U+1EB7t c\U+1EAFt, " (itoa (length lst)) " hatch."))
          (setq skip 0 used nil)
          (setq *PL:DIMS* nil mssL (PL:AdLoadMss)) ; doc 1 lan, khong mo tap chon rieng cho tung mat cat
          (foreach e lst
            (setq ctr (PL:HatchCenter e) idx (if ctr (PL:SecIndex (car ctr) (cadr ctr) secs) nil)
                  loops (PL:HatchOuterPts e))
            ;; *PL:HCDIM* khac nil: chi tinh phan hatch nam trong cac dim do, mat cat khong co dim thi bo qua; nil: lay tron hatch
            (setq sec (if idx (nth idx secs) nil) hit nil)
            (if (and idx loops (> (PL:LoopsArea loops) 1e-6))
              (foreach iv (PL:HuuCoSpans loops (cadr sec) (caddr sec) *PL:HCDIM*)
              (if (setq ext (PL:HuuCoClip loops (car iv) (cadr iv))) (progn
                (setq used (cons idx used) hit T)
                (if (assoc idx cache)
                  (setq mss (cdr (assoc idx cache)))
                  (progn
                    (setq mss (PL:AdMss mssL (cadr sec) (caddr sec))
                          cache (cons (cons idx mss) cache))
                    (if (null mss)
                      (prompt (strcat "\n[C\U+1EA3nh b\U+00E1o] Km " (PL:FmtKm (car sec)) ": kh\U+00F4ng th\U+1EA5y text MSS, b\U+1ECF c\U+1ED9t cao \U+0111\U+1ED9.")))))
                (setq cx (cadr sec))
                (setq dL (/ (- cx (car ext)) us) dR (/ (- (cadr ext) cx) us)
                      eL (PL:HuuCoElev mss (nth 2 ext) us) eR (PL:HuuCoElev mss (nth 3 ext) us))
                (cond
                  ((and (> dL 1e-6) (> dR 1e-6))
                    ;; hatch nam ca 2 ben tim: cat tai tim (Y cua text ten coc), moi ben 1 dong, gan = tai tim
                    (setq yc (PL:HuuCoYAt loops cx))
                    (if yc
                      (setq nL (list 0.0 (PL:HuuCoElev mss yc us)) nR nL)
                      (progn   ; hatch bi dut quanh tim: lay dinh gan tim nhat moi ben
                        (setq pL (PL:HuuCoNear loops cx -1) pR (PL:HuuCoNear loops cx 1))
                        (setq nL (if pL (list (/ (- cx (car pL)) us) (PL:HuuCoElev mss (cadr pL) us)) (list 0.0 nil))
                              nR (if pR (list (/ (- (car pR) cx) us) (PL:HuuCoElev mss (cadr pR) us)) (list 0.0 nil)))))
                    (if yc (setq nR nL))
                    (setq rows (cons (list (car sec) (nth 3 sec) "Tr\U+00E1i" (car nL) (cadr nL) dL eL) rows))
                    (setq rows (cons (list (car sec) (nth 3 sec) "Ph\U+1EA3i" (car nR) (cadr nR) dR eR) rows)))
                  ((<= dL 1e-6)   ; hatch hoan toan ben phai
                    (setq rows (cons (list (car sec) (nth 3 sec) "Ph\U+1EA3i" (- dL) eL dR eR) rows)))
                  (T              ; hatch hoan toan ben trai
                    (setq rows (cons (list (car sec) (nth 3 sec) "Tr\U+00E1i" (- dR) eR dL eL) rows))))))))
            (if (not hit) (setq skip (1+ skip))))
          (if (> skip 0) (prompt (strcat "\n[C\U+1EA3nh b\U+00E1o] " (itoa skip) " hatch " (if *PL:HCDIM* (strcat "n\U+1EB1m ngo\U+00E0i ph\U+1EA1m vi dim " *PL:HCDIM* " ho\U+1EB7c ") "") "kh\U+00F4ng thu\U+1ED9c m\U+1EB7t c\U+1EAFt n\U+00E0o, b\U+1ECF qua.")))
          ;; Tuy chon: them dong trong cho cac coc khong co vet huu co
          (if (= (PL:GetCfg "hc_all") 1)
            (progn
              (setq i 0)
              (foreach sec secs
                (if (not (member i used))
                  (setq rows (cons (list (car sec) (nth 3 sec) "-" nil nil nil nil) rows)))
                (setq i (1+ i)))))
          (if rows
            (progn
              (setq rows (PL:HuuCoMerge rows))
              (setq rows (vl-sort rows '(lambda (a b) (or (< (car a) (car b)) (and (= (car a) (car b)) (or (< (nth 2 a) (nth 2 b)) (and (= (nth 2 a) (nth 2 b)) (< (if (nth 3 a) (nth 3 a) 0.0) (if (nth 3 b) (nth 3 b) 0.0)))))))))
              (setq *PL:LASTROWS* rows) (setq prec (PL:GetCfg "prec") txtH (PL:GetCfg "txt_h"))
              (prompt (strcat "\n==> " (itoa (length rows)) " d\U+00F2ng k\U+1EBFt qu\U+1EA3. M\U+1ED7i b\U+00EAn tim m\U+1ED9t d\U+00F2ng; hatch n\U+1EB1m c\U+1EA3 2 b\U+00EAn \U+0111\U+01B0\U+1EE3c c\U+1EAFt t\U+1EA1i tim."))
              (if *PL:OLD_OSMODE* (setvar "OSMODE" *PL:OLD_OSMODE*))
              (if (= (PL:GetCfg "hc_table") 1)
                (progn
                  (setq insPt (getpoint "\nCh\U+1ECDn \U+0111i\U+1EC3m \U+0111\U+1EB7t b\U+1EA3ng (Enter \U+0111\U+1EC3 b\U+1ECF qua): "))
                  (setvar "OSMODE" 0)
                  (if insPt (PL:HuuCoTable doc ms insPt rows prec txtH))))
              (if (= (PL:GetCfg "hc_csv") 1) (PL:HuuCoCsv rows prec))
            )
            (prompt "\nKh\U+00F4ng c\U+00F3 d\U+1EEF li\U+1EC7u.")
          )
        )
      )
      (PL:EndSys doc)
    )
  )
  (princ)
)

;;; ----------------------------------------------------------------------------
;;; PLAODUONG: chia lop thi cong ket cau ao duong (soi do + cap phoi da dam)
;;; ----------------------------------------------------------------------------
;; Tu duoi len: (ten chieu-day-1-lop so-lop do-chat). Danh so tu tren xuong: lop duoi = 2, lop tren = 1
(setq PL:AD-LAYERS '(("S\U+1ECFi \U+0111\U+1ECF" 0.15 2 "K98") ("CP\U+0110D" 0.20 2 "K98")))
(setq PL:AD-HSOI 0.30)            ; day cap phoi cao hon day soi do (m): dung de nhan ra day ao duong
(setq PL:AD-LYTK "BK-TN-TK")      ; polyline mat duong thiet ke + day ao duong
(setq PL:AD-LYCOR "BK-CORIDOR")   ; line ranh gioi cac lop ao duong

(defun PL:AdY (ref x / p q)
  ;; Y tai x tren duong thang keo dai cua doan ref
  (setq p (car ref) q (cadr ref))
  (+ (cadr p) (* (- (cadr q) (cadr p)) (/ (- x (car p)) (- (car q) (car p)))))
)

(defun PL:AdFlat (a b)
  ;; doan gan nam ngang (doc < 12%), khong qua ngan
  (and (> (abs (- (car a) (car b))) (* 0.05 (PL:US)))
       (< (abs (- (cadr a) (cadr b))) (* 0.12 (abs (- (car a) (car b))))))
)

(defun PL:AdRange (pls lns cx sg / us pl a b l segs ref rl best bl xs far)
  ;; Pham vi ao duong 1 ben (sg = -1 trai, +1 phai): (cach-tim-gan cach-tim-xa doan-day-soi-do) theo don vi ve; nil neu khong co.
  ;; Day ao duong = polyline TK co net CORIDOR song song nam cao hon dung PL:AD-HSOI. Bien gan tim lay theo net do
  ;; (doan dau cau: ao duong vao sat dai phan cach, vuot qua polyline day); bien xa lay theo polyline day.
  (setq us (PL:US) bl 0.0)
  (foreach pl pls
    (setq segs nil ref nil rl 0.0 a (car pl))
    (foreach b (cdr pl)
      (if (and (PL:AdFlat a b) (> (* sg (- (* 0.5 (+ (car a) (car b))) cx)) 0.0))
        (progn
          (setq segs (cons (list a b) segs) l (abs (- (car a) (car b))))
          (if (> l rl) (setq rl l ref (list a b)))))
      (setq a b))
    (if ref
      (foreach ln lns
        (setq a (car ln) b (cadr ln) l (abs (- (car a) (car b))))
        (if (and (> l bl) (> (* sg (- (* 0.5 (+ (car a) (car b))) cx)) 0.0)
                 (< (abs (- (cadr a) (PL:AdY ref (car a)) (* PL:AD-HSOI us))) (* 0.02 us))
                 (< (abs (- (cadr b) (PL:AdY ref (car b)) (* PL:AD-HSOI us))) (* 0.02 us)))
          (progn
            (setq bl l xs (list (* sg (- (car a) cx)) (* sg (- (car b) cx))) far (apply 'max xs))
            (foreach s segs
              (if (and (< (abs (- (cadr (car s)) (PL:AdY ref (car (car s))))) (* 0.05 us))
                       (< (abs (- (cadr (cadr s)) (PL:AdY ref (car (cadr s))))) (* 0.05 us)))
                (setq far (max far (* sg (- (car (car s)) cx)) (* sg (- (car (cadr s)) cx))))))
            (setq best (list (apply 'min xs) far ref)))))))
  best
)

(defun PL:AdRows (km coc cx rg sg mss / us d rows i xn xf y side)
  ;; 4 dong (tu duoi len) cho 1 ben, cung cau truc dong voi PHANLOP
  (setq us (PL:US) d 0.0 xn (+ cx (* sg (car rg))) xf (+ cx (* sg (cadr rg)))
        side (if (< sg 0) "Tr\U+00E1i" "Ph\U+1EA3i"))
  (foreach ly PL:AD-LAYERS
    (setq i (nth 2 ly))
    (repeat (nth 2 ly)
      (setq rows (cons (list "" (strcat (car ly) " L" (itoa i)) (nth 3 ly) d (+ d (nth 1 ly)) (nth 1 ly)
                             (* (nth 1 ly) (/ (- (cadr rg) (car rg)) us)) km side
                             (/ (car rg) us) (/ (cadr rg) us) (/ (- (cadr rg) (car rg)) us)
                             (PL:HuuCoElev mss (+ (PL:AdY (caddr rg) xn) (* (+ d (nth 1 ly)) us)) us)
                             (PL:HuuCoElev mss (+ (PL:AdY (caddr rg) xf) (* (+ d (nth 1 ly)) us)) us)
                             (if coc coc ""))
                       rows)
            d (+ d (nth 1 ly)) i (1- i))))
  (reverse rows)
)

(defun PL:AdDraw (cx rg sg / us d y ref xn xf xm n h)
  ;; Ke duong chia giua 2 lop cung vat lieu (ranh gioi soi do / cap phoi da co san) va ghi ten lop
  (setq us (PL:US) d 0.0 ref (caddr rg) xn (+ cx (* sg (car rg))) xf (+ cx (* sg (cadr rg))) xm (* 0.5 (+ xn xf)))
  (foreach ly PL:AD-LAYERS
    (setq n (nth 2 ly) h (nth 1 ly))
    (repeat n
      (if (< n (nth 2 ly))
        (entmake (list '(0 . "LINE") '(8 . "PL_AD_DUONG_CHIA") (list 10 xn (+ (PL:AdY ref xn) (* d us)) 0.0)
                       (list 11 xf (+ (PL:AdY ref xf) (* d us)) 0.0))))
      (setq y (+ (PL:AdY ref xm) (* (+ d (* 0.5 h)) us)))
      (PL:AdLabel xm y h (strcat (car ly) " L" (itoa n)))
      (setq d (+ d h) n (1- n))))
)

;; Lop nhua (duoi len): (ten chieu-day do-sau-day-so-voi-mat-duong do-chat)
(setq PL:AD-NHUA '(("BTNC19" 0.07 0.12 "K98") ("BTNC12.5" 0.05 0.05 "K98")))

(defun PL:AdOnTop (p segs d us / ok)
  ;; T neu diem p nam dung do sau d duoi mat duong thiet ke (segs = cac doan gan nam ngang cua mat duong)
  (foreach s segs
    (if (and (null ok) (>= (car p) (- (min (car (car s)) (car (cadr s))) (* 0.03 us)))
             (<= (car p) (+ (max (car (car s)) (car (cadr s))) (* 0.03 us)))
             (< (abs (- (PL:AdY s (car p)) (cadr p) (* d us))) (* 0.006 us)))
      (setq ok T)))
  ok
)

(defun PL:AdPave (pls lns cx sg d / us w top wt a segs res out u1 u2 p q)
  ;; Cac doan day lop nhua o do sau d ben sg, da cat tai tim va noi lien: ((gan y-gan xa y-xa) ...) tu tim ra
  (setq us (PL:US) wt 0.0)
  (foreach pl pls   ; mat duong thiet ke = polyline TK rong nhat
    (setq w (- (apply 'max (mapcar 'car pl)) (apply 'min (mapcar 'car pl))))
    (if (> w wt) (setq wt w top pl)))
  (setq a (car top))
  (foreach b (cdr top) (if (PL:AdFlat a b) (setq segs (cons (list a b) segs))) (setq a b))
  (foreach ln lns
    (if (and (PL:AdOnTop (car ln) segs d us) (PL:AdOnTop (cadr ln) segs d us))
      (progn
        (setq u1 (* sg (- (car (car ln)) cx)) u2 (* sg (- (car (cadr ln)) cx)) p (max 0.0 (min u1 u2)) q (max u1 u2))
        (if (> (- q p) (* 0.02 us))
          (setq res (cons (list p (PL:AdY ln (+ cx (* sg p))) q (PL:AdY ln (+ cx (* sg q)))) res))))))
  (setq res (vl-sort res '(lambda (m n) (< (car m) (car n)))))
  (foreach r res
    (if (and out (<= (car r) (+ (nth 2 (car out)) (* 0.02 us))))
      (if (> (nth 2 r) (nth 2 (car out)))
        (setq out (cons (list (car (car out)) (cadr (car out)) (nth 2 r) (nth 3 r)) (cdr out))))
      (setq out (cons r out))))
  (reverse out)
)

(defun PL:AdPaveRows (km coc cx pls lns sg mss / us pc w rows)
  ;; 1 dong cho moi lop nhua; be rong = tong cac doan (khong tinh khe dai phan cach)
  (setq us (PL:US))
  (foreach ly PL:AD-NHUA
    (if (setq pc (PL:AdPave pls lns cx sg (nth 2 ly)))
      (progn
        (setq w (/ (apply '+ (mapcar '(lambda (r) (- (nth 2 r) (car r))) pc)) us))
        (setq rows (cons (list "" (car ly) (nth 3 ly) 0.0 (nth 1 ly) (nth 1 ly) (* w (nth 1 ly)) km
                               (if (< sg 0) "Tr\U+00E1i" "Ph\U+1EA3i") (/ (car (car pc)) us) (/ (nth 2 (last pc)) us) w
                               (PL:HuuCoElev mss (+ (cadr (car pc)) (* (nth 1 ly) us)) us)
                               (PL:HuuCoElev mss (+ (nth 3 (last pc)) (* (nth 1 ly) us)) us)
                               (if coc coc ""))
                         rows)))))
  (reverse rows)
)

(defun PL:AdPaveDraw (cx pls lns sg / us pc b x y)
  ;; Ghi ten lop nhua o giua doan rong nhat (ranh gioi cac lop nhua da co san trong ban ve)
  (setq us (PL:US))
  (foreach ly PL:AD-NHUA
    (setq b nil)
    (foreach r (PL:AdPave pls lns cx sg (nth 2 ly))
      (if (or (null b) (> (- (nth 2 r) (car r)) (- (nth 2 b) (car b)))) (setq b r)))
    (if b
      (PL:AdLabel (+ cx (* sg 0.5 (+ (car b) (nth 2 b)))) (+ (* 0.5 (+ (cadr b) (nth 3 b))) (* 0.5 (nth 1 ly) us)) (nth 1 ly) (car ly)))))

(defun PL:AdStyle ()
  ;; Kieu chu rieng dung Arial: font SHX cua kieu Standard thuong khong co chu tieng Viet (hien dau ?)
  (if (null (tblsearch "STYLE" "PL_ARIAL"))
    (entmake '((0 . "STYLE") (100 . "AcDbSymbolTableRecord") (100 . "AcDbTextStyleTableRecord") (2 . "PL_ARIAL") (70 . 0)
               (40 . 0.0) (41 . 1.0) (50 . 0.0) (71 . 0) (42 . 0.2) (3 . "arial.ttf") (4 . ""))))
  "PL_ARIAL"
)

(defun PL:AdLabel (x y h s)
  (entmake (list '(0 . "TEXT") '(8 . "PL_AD_TEXT") (list 10 x y 0.0) (list 11 x y 0.0)
                 (cons 40 (min (PL:GetCfg "txt_h") (* 0.6 h (PL:US)))) (cons 1 s)
                 (cons 7 (PL:AdStyle)) '(72 . 1) '(73 . 2)))
)

(defun PL:AdLoadMss (/ ss i d v fs res yt b)
  ;; Doc 1 lan moi text MSS va 3DFACE trong Model Space: ((x y cao-do Y-goc co-3dface) ...)
  ;; (khong mo tap chon rieng cho tung mat cat: AutoCAD gioi han so tap chon dang mo)
  (setq i 0 ss (ssget "_X" '((0 . "3DFACE") (410 . "Model"))))
  (while (and ss (< i (sslength ss)))
    (setq d (vl-remove-if-not '(lambda (q) (member (car q) '(10 11 12 13))) (entget (ssname ss i))))
    (setq fs (cons (list (apply 'min (mapcar 'cadr d)) (apply 'max (mapcar 'cadr d))
                         (apply 'min (mapcar 'caddr d)) (apply 'max (mapcar 'caddr d))) fs) i (1+ i)))
  (setq i 0 ss (ssget "_X" '((0 . "TEXT,MTEXT") (1 . "*[Mm][Ss][Ss]*") (410 . "Model"))))
  (while (and ss (< i (sslength ss)))
    (setq d (entget (ssname ss i)) i (1+ i) b nil)
    (if (setq v (PL:MssValue (cdr (assoc 1 d))))
      (progn
        (setq yt (caddr (assoc 10 d)))
        ;; canh tren 3DFACE ngay duoi text (cung quy tac voi PL:MssFaceY)
        (foreach f fs
          (if (and (<= (car f) (+ (cadr (assoc 10 d)) 0.5)) (>= (cadr f) (- (cadr (assoc 10 d)) 0.5))
                   (>= (nth 3 f) (- yt (* 4.0 (PL:US)))) (<= (nth 3 f) (+ yt 0.1)) (or (null b) (> (nth 3 f) b)))
            (setq b (nth 3 f))))
        (setq res (cons (list (cadr (assoc 10 d)) yt v (if b b yt) (if b T nil)) res)))))
  res
)

(defun PL:AdMss (lst kx ky / us bd dist best)
  ;; (Y-goc cao-do) cua mat cat tai text Km (kx ky); uu tien text MSS co 3DFACE, gan tim nhat
  (setq us (PL:US) bd 1e99)
  (foreach m lst
    (if (and (< (abs (- (car m) kx)) (* 42.0 us)) (> (cadr m) (- ky (* 15.0 us))) (< (cadr m) (+ ky (* 3.0 us))))
      (progn
        (setq dist (+ (abs (- (car m) kx)) (* 0.25 (abs (- (cadr m) ky))) (if (nth 4 m) 0.0 1e6)))
        (if (< dist bd) (setq bd dist best (list (nth 3 m) (nth 2 m)))))))
  best
)

(defun PL:AdClear (secs / ss i d p k n)
  ;; Xoa duong chia / ten lop cu cua PLAODUONG, chi trong cac mat cat dang lam lai
  (setq i 0 n 0 ss (ssget "_X" '((8 . "PL_AD_DUONG_CHIA,PL_AD_TEXT") (410 . "Model"))))
  (while (and ss (< i (sslength ss)))
    (setq d (entget (ssname ss i)) p (cdr (assoc 10 d)) k (PL:SecIndex (car p) (cadr p) secs))
    (if (and k (< (abs (- (cadr p) (- (caddr (nth k secs)) (* 3.5 (PL:US))))) (* 7.0 (PL:US))))
      (progn (entdel (ssname ss i)) (setq n (1+ n))))
    (setq i (1+ i)))
  n
)

(defun C:PLAODUONG (/ doc ms ss st i e d a b us secs pls lns k sec mssL mss rg sg rows miss prec txtH insPt tot r
                      *PL:TBLTITLE* *PL:TBLLAYER* *PL:TBLSTYLE* *PL:CSVNAME* *error*)
  (if (null *PL:CFG*) (PL:LoadConfigFromEnv))
  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object)) ms (vla-get-ModelSpace doc) us (PL:US))
  (defun *error* (msg)
    (if (and msg (not (wcmatch (strcase msg) "*BREAK*,*CANCEL*,*EXIT*"))) (prompt (strcat "\n[PLAODUONG Error]: " msg)))
    (PL:EndSys doc)
    (princ))
  (prompt "\nQu\U+00E9t ch\U+1ECDn c\U+00E1c m\U+1EB7t c\U+1EAFt c\U+1EA7n chia l\U+1EDBp \U+00E1o \U+0111\U+01B0\U+1EDDng (g\U+1ED3m c\U+1EA3 text Km): ")
  (setq ss (ssget (list '(-4 . "<OR") '(0 . "TEXT,MTEXT")
                        '(-4 . "<AND") '(0 . "LWPOLYLINE") (cons 8 PL:AD-LYTK) '(-4 . "AND>")
                        '(-4 . "<AND") '(0 . "LINE") (cons 8 PL:AD-LYCOR) '(-4 . "AND>") '(-4 . "OR>"))))
  (PL:BeginSys doc)
  ;; tach 1 lan: text -> mat cat, polyline day / mat duong, line gan nam ngang
  (setq i 0 st (ssadd))
  (while (and ss (< i (sslength ss)))
    (setq e (ssname ss i) d (entget e) i (1+ i))
    (cond
      ((= (cdr (assoc 0 d)) "LINE")
        (setq a (cdr (assoc 10 d)) b (cdr (assoc 11 d)))
        (if (and (> (abs (- (car a) (car b))) (* 0.1 us)) (PL:AdFlat a b)) (setq lns (cons (list a b) lns))))
      ((= (cdr (assoc 0 d)) "LWPOLYLINE")
        (setq pls (cons (mapcar 'cdr (vl-remove-if-not '(lambda (q) (= (car q) 10)) d)) pls)))
      ((wcmatch (strcase (cdr (assoc 1 d))) "*KM*") (ssadd e st))))
  (setq secs (PL:Sections st))
  (if (null secs)
    (prompt "\nKh\U+00F4ng t\U+00ECm th\U+1EA5y text Km trong v\U+00F9ng ch\U+1ECDn. H\U+00E3y qu\U+00E9t c\U+1EA3 text Km c\U+1EE7a m\U+1EB7t c\U+1EAFt.")
    (progn
      (prompt (strcat "\nT\U+00ECm th\U+1EA5y " (itoa (length secs)) " m\U+1EB7t c\U+1EAFt."))
      ;; gan tung net vao mat cat cua no: ((k net) ...) -> danh sach theo k
      (setq pls (PL:AdSplit pls secs) lns (PL:AdSplit lns secs) mssL (PL:AdLoadMss) k 0)
      (PL:EnsureLayer doc "PL_AD_DUONG_CHIA" 30) (PL:EnsureLayer doc "PL_AD_TEXT" 2)
      (PL:AdClear secs)
      (foreach sec secs
        (setq mss (PL:AdMss mssL (cadr sec) (caddr sec)))
        (if (null mss) (prompt (strcat "\n[C\U+1EA3nh b\U+00E1o] Km " (PL:FmtKm (car sec)) ": kh\U+00F4ng th\U+1EA5y text MSS, b\U+1ECF c\U+1ED9t cao \U+0111\U+1ED9.")))
        (foreach sg '(-1 1)
          (if (setq rg (PL:AdRange (cdr (assoc k pls)) (cdr (assoc k lns)) (cadr sec) sg))
            (progn
              (setq rows (append (reverse (PL:AdRows (car sec) (nth 3 sec) (cadr sec) rg sg mss)) rows))
              (PL:AdDraw (cadr sec) rg sg))
            (prompt (strcat "\n[B\U+1ECF qua] Km " (PL:FmtKm (car sec)) (if (< sg 0) " b\U+00EAn tr\U+00E1i" " b\U+00EAn ph\U+1EA3i") ": kh\U+00F4ng th\U+1EA5y n\U+00E9t \U+0111\U+00E1y \U+00E1o \U+0111\U+01B0\U+1EDDng.")))
          (setq rows (append (reverse (PL:AdPaveRows (car sec) (nth 3 sec) (cadr sec) (cdr (assoc k pls)) (cdr (assoc k lns)) sg mss)) rows))
          (PL:AdPaveDraw (cadr sec) (cdr (assoc k pls)) (cdr (assoc k lns)) sg))
        (setq k (1+ k)))
      (setq rows (PL:SortByKm (PL:FilterSide (reverse rows) (PL:GetCfg "out_side"))))
      (if rows
        (progn
          (setq *PL:LASTROWS* rows prec (PL:GetCfg "prec") txtH (PL:GetCfg "txt_h")
                *PL:TBLTITLE* "B\U+1EA2NG TH\U+1ED0NG K\U+00CA PH\U+00C2N L\U+1EDAP K\U+1EBET C\U+1EA4U \U+00C1O \U+0110\U+01AF\U+1EDCNG" *PL:TBLLAYER* "PL_AD_BANG" *PL:TBLSTYLE* (PL:AdStyle) *PL:CSVNAME* "ThongKe_AoDuong")
          (prompt (strcat "\n==> Ho\U+00E0n th\U+00E0nh! " (itoa (length rows)) " l\U+1EDBp."))
          (foreach ly (append PL:AD-LAYERS PL:AD-NHUA)
            (setq tot 0.0)
            (foreach r rows (if (wcmatch (nth 1 r) (strcat (car ly) "*")) (setq tot (+ tot (nth 6 r)))))
            (prompt (strcat " " (car ly) ": " (rtos tot 2 prec) " m2.")))
          (if *PL:OLD_OSMODE* (setvar "OSMODE" *PL:OLD_OSMODE*))
          (setq insPt (getpoint "\nCh\U+1ECDn \U+0111i\U+1EC3m \U+0111\U+1EB7t b\U+1EA3ng th\U+1ED1ng k\U+00EA (Enter \U+0111\U+1EC3 b\U+1ECF qua): "))
          (setvar "OSMODE" 0)
          (if insPt (PL:InsertCADTable doc ms insPt rows prec txtH))
          (initget "Co Khong")
          (if (= (getkword "\nXu\U+1EA5t file CSV? [Co/Khong] <Khong>: ") "Co") (PL:ExportCSV rows prec)))
        (prompt "\nKh\U+00F4ng c\U+00F3 d\U+1EEF li\U+1EC7u."))))
  (PL:EndSys doc)
  (princ)
)

(defun PL:AdSplit (lst secs / k c res m)
  ;; Chia cac net (danh sach diem) theo mat cat: ((k net net ...) ...)
  (foreach p lst
    (setq m (list (* 0.5 (+ (car (car p)) (car (last p)))) (* 0.5 (+ (cadr (car p)) (cadr (last p))))))
    (if (setq k (PL:SecIndex (car m) (cadr m) secs))
      (if (setq c (assoc k res))
        (setq res (subst (cons k (cons p (cdr c))) c res))
        (setq res (cons (list k p) res)))))
  res
)

;;; ================================================================
;;; PLMUONG: doc MCN muong (bang CAO DO THIET KE / K/C LE / CD TU NHIEN)
;;; -> xuat CSV 2 diem canh day + 2 diem canh dinh, S dao, S dap, L tam lat
;;; ================================================================
(defun PL:MgClean (s / p q)
  ;; bo ma dinh dang MTEXT {\C2; ... } va lay co mau C2 (diem day)
  (while (setq p (vl-string-search "\\" s))
    (setq q (vl-string-search ";" s p))
    (setq s (if q (strcat (substr s 1 p) (substr s (+ q 2))) (substr s 1 p))))
  (vl-string-trim " " (vl-string-translate "{}" "  " s)))

(defun PL:MgNum (s / t0)
  (setq t0 (PL:MgClean s))
  (if (= (substr t0 1 1) "-")
    (if (PL:ParseNumStr (substr t0 2)) (- (PL:ParseNumStr (substr t0 2))))
    (PL:ParseNumStr t0)))

(defun PL:MgLabel (s / u)
  ;; 1=S.dao 2=S.dap 3=L.Tam lat 4=CAO DO THIET KE ; nil = khac
  (setq u (PL:MgClean s))
  (cond ((wcmatch u "S. ??o") 1) ((wcmatch u "S. ??p") 2)
        ((wcmatch (strcase u) "L. T?M L?T") 3)
        ((wcmatch (strcase u) "*CAO ?? THI?T K?*") 4)))

(defun PL:MgSlope (x y) (if (and x y) (- x y)))

(defun PL:MgLays (lay col)
  ;; Loai net: taluy dap ve tren DBAO, hoac mau vang (2) tren BK-TN-TK / BK-BANG TN-TEXT / cpa -> "DBAO"
  (setq lay (strcase lay))
  (cond
    ((= lay "BK-TN-TK") (cond ((= col 1) (list lay)) ((= col 2) (list "DBAO"))))
    ((= lay "BK-BANG TN-TEXT") (if (= col 2) (list "DBAO")))
    ((and (= lay "CPA") (= col 2)) (list lay "DBAO"))
    (T (list lay))))

(defun PL:MgItems (ss / i d s n lb res)
  ;; -> (list titles labels nums); title=(x y coc km) label=(x y kind) num=(x y val c2)
  (setq i 0)
  (while (< i (sslength ss))
    (setq d (entget (ssname ss i)) s (cdr (assoc 1 d)) i (1+ i))
    (cond
      ((wcmatch (cdr (assoc 0 d)) "LINE,LWPOLYLINE")
        (setq s (vl-remove-if-not '(lambda (x) (or (= (car x) 10) (and (= (car x) 11) (= (cdr (assoc 0 d)) "LINE")))) d))
        (foreach lb (PL:MgLays (cdr (assoc 8 d)) (cdr (assoc 62 d)))
          (if (or (= (cdr (assoc 0 d)) "LWPOLYLINE") (member lb '("DAY" "DBAO")))
            (setq res (cons (list 3 (cdr (assoc 10 d)) lb (mapcar 'cdr s)) res)))))
      ((and (wcmatch (strcase s) "*KM*") (/= (PL:ExtractCocName s) "") (PL:ExtractKm s))
        (setq res (cons (list 0 (cdr (assoc 10 d)) (PL:MgClean (PL:ExtractCocName s)) (PL:ExtractKm s)) res)))
      ((setq lb (PL:MgLabel s)) (setq res (cons (list 1 (cdr (assoc 10 d)) lb) res)))
      ((setq n (PL:MgNum s)) (setq res (cons (list 2 (cdr (assoc 10 d)) n (and (vl-string-search "\\C2" s) T)) res)))))
  res)

(defun PL:MgNear (items x0 y0 / r)
  (foreach it items
    (if (and (< (abs (- (car (cadr it)) x0)) 22.0) (< (abs (- (cadr (cadr it)) y0)) 20.0))
      (setq r (cons (list (car it) (- (car (cadr it)) x0) (- (cadr (cadr it)) y0) (caddr it) (cadddr it)) r))))
  r)

(defun PL:MgLabelVal (nb kind / ly best v)
  ;; nhan o dx -18..-5, |dy|<2.5; gia tri = so gan nhat ben phai 2..9 cung dong
  (foreach a nb
    (if (and (= (car a) 1) (= (nth 3 a) kind) (< -18 (cadr a) -5) (< (abs (caddr a)) 2.5)
             (or (null ly) (< (abs (caddr a)) (abs (caddr ly)))))
      (setq ly a)))
  (if ly
    (foreach a nb
      (if (and (= (car a) 2) (< (+ (cadr ly) 2) (cadr a) (+ (cadr ly) 9)) (< (abs (- (caddr a) (caddr ly))) 0.4)
               (or (null best) (< (cadr a) (cadr best))))
        (setq best a))))
  (if best (nth 3 best)))

(defun PL:MgRow (nb dy / r)
  ;; cac so tren hang dy (+-0.2), -15<dx<15, sap theo dx
  (foreach a nb
    (if (and (= (car a) 2) (< (abs (- (caddr a) dy)) 0.2) (< -15 (cadr a) 15)) (setq r (cons a r))))
  (vl-sort r '(lambda (p q) (< (cadr p) (cadr q)))))

(defun PL:MgSection (title items / x0 y0 nb lt pts kc tn n t0 off i emin bl br note dao dap lat tnv)
  (setq x0 (car (cadr title)) y0 (cadr (cadr title)) nb (PL:MgNear items x0 y0))
  (setq dao (PL:MgLabelVal nb 1) dap (PL:MgLabelVal nb 2) lat (PL:MgLabelVal nb 3))
  (foreach a nb
    (if (and (= (car a) 1) (= (nth 3 a) 4) (< -16 (caddr a) -3) (< -20 (cadr a) -8) (or (null lt) (> (caddr a) lt)))
      (setq lt (caddr a))))
  (if lt
    (progn
      (setq pts (PL:MgRow nb lt) kc (mapcar '(lambda (a) (nth 3 a)) (PL:MgRow nb (- lt 1.4))))
      (foreach a nb
        (if (and (= (car a) 2) (< (abs (- (caddr a) (- lt 2.8))) 0.2) (or (null tn) (< (abs (cadr a)) (abs (cadr tn))))) (setq tn a)))
      (setq tnv (if tn (nth 3 tn)))))
  (setq n (length pts))
  (if (< n 3)
    (list (caddr title) (cadddr title) nil nil nil nil nil nil nil nil nil nil tnv dao dap lat "Thi\U+1EBFu s\U+1ED1 li\U+1EC7u cao \U+0111\U+1ED9 thi\U+1EBFt k\U+1EBF")
    (progn
      ;; diem tim = dx gan 0
      (setq t0 0 i 0)
      (foreach a pts (if (< (abs (cadr a)) (abs (cadr (nth t0 pts)))) (setq t0 i)) (setq i (1+ i)))
      (if (= (length kc) (1- n))
        (progn
          (setq off (list 0.0) i (1- t0))
          (while (>= i 0) (setq off (cons (- (car off) (nth i kc)) off) i (1- i)))
          (setq i (1+ t0))
          (while (< i n) (setq off (append off (list (+ (last off) (nth (1- i) kc)))) i (1+ i))))
        (setq off (mapcar 'cadr pts) note "Offset theo v\U+1ECB tr\U+00ED ch\U+1EEF (thi\U+1EBFu K/C l\U+1EBB)"))
      (setq emin (apply 'min (mapcar '(lambda (a) (nth 3 a)) pts)) i 0)
      (foreach a pts (if (< (abs (- (nth 3 a) emin)) 0.005) (progn (if (null bl) (setq bl i)) (setq br i))) (setq i (1+ i)))
      (if (/= n 5) (setq note (strcat (if note (strcat note "; ") "") "MCN " (itoa n) " \U+0111i\U+1EC3m - ki\U+1EC3m tra")))
      (if (or (= bl 0) (= br (1- n))) (setq note (strcat (if note (strcat note "; ") "") "C\U+1EA1nh \U+0111\U+00E1y tr\U+00F9ng \U+0111\U+1EC9nh")))
      (list (caddr title) (cadddr title)
            (nth bl off) (nth 3 (nth bl pts)) (nth br off) (nth 3 (nth br pts))
            (car off) (nth 3 (car pts)) (last off) (nth 3 (last pts))
            (- (nth br off) (nth bl off)) (- (last off) (car off))
            tnv dao dap lat (if note note "")))))

(defun PL:MgCsvName (rows pre / kms lo hi)
  (setq kms (mapcar 'cadr rows) lo (apply 'min kms) hi (apply 'max kms))
  (strcat pre (if (< (- hi lo) 0.005) (strcat "_Km" (PL:FmtKm lo)) (strcat "_Km" (PL:FmtKm lo) "_Km" (PL:FmtKm hi))) ".csv"))

(defun PL:MgHeader ()
  (list "STT" "T\U+00EAn c\U+1ECDc" "Km"
        "\U+0110\U+00E1y \U+0111\U+00E0o tr\U+00E1i - c\U+00E1ch tim (m)" "\U+0110\U+00E1y \U+0111\U+00E0o tr\U+00E1i - C\U+0110 (m)"
        "\U+0110\U+00E1y \U+0111\U+00E0o ph\U+1EA3i - c\U+00E1ch tim (m)" "\U+0110\U+00E1y \U+0111\U+00E0o ph\U+1EA3i - C\U+0110 (m)"
        "\U+0110\U+1EC9nh \U+0111\U+00E0o tr\U+00E1i - c\U+00E1ch tim (m)" "\U+0110\U+1EC9nh \U+0111\U+00E0o tr\U+00E1i - C\U+0110 (m)"
        "\U+0110\U+1EC9nh \U+0111\U+00E0o ph\U+1EA3i - c\U+00E1ch tim (m)" "\U+0110\U+1EC9nh \U+0111\U+00E0o ph\U+1EA3i - C\U+0110 (m)"
        "B \U+0111\U+00E1y \U+0111\U+00E0o (m)" "B \U+0111\U+1EC9nh \U+0111\U+00E0o (m)" "C\U+0110 \U+0111\U+00E1y m\U+01B0\U+01A1ng TK (m)"
        "L t\U+1EA5m l\U+00E1t (m)" "Ghi ch\U+00FA"))

;; ---- 4 goc ho dao -------------------------------------------------------
;; Muong co tam lat: moi goc co polyline cpa = dao (canh ngoai day ho + cao do day ho);
;;   goc khong co cpa = dap: dinh dap lay giao cua net layer day (mat duoi tam lat) voi tn, khong giao thi ghi chu "Dap" vao o. Muong dat: 4 goc cua polyline BK-TN-TK mau do.
(defun PL:MgDap () "\U+0110\U+1EAFp")

(defun PL:MgAddNote (s add) (if (or (null s) (= s "")) add (strcat s "; " add)))

(defun PL:MgPolys (title polys lay / x0 y0 rel res)
  ;; cac polyline cua layer lay thuoc mat cat, toa do so voi tim
  (setq x0 (car (cadr title)) y0 (cadr (cadr title)))
  (foreach pl polys
    (if (and (= (caddr pl) lay) (< (abs (- (car (car (cadddr pl))) x0)) 10.5) (< (abs (- (cadr (car (cadddr pl))) y0)) 12.0))   ; loc nhanh theo dinh dau
      (progn
        (setq rel (mapcar '(lambda (q) (list (- (car q) x0) (- (cadr q) y0))) (cadddr pl)))
        (if (vl-every '(lambda (q) (and (< (abs (car q)) 10.5) (< -12.0 (cadr q) 2.0))) rel)
          (setq res (cons rel res))))))
  res)

(defun PL:MgBk4 (rds / pt best w lo hi ym bot)
  ;; polyline BK-TN-TK rong nhat di qua tim -> (xbl ybl xbr ybr xtl ytl xtr ytr); bo doan gan ngang (doc < 10%) o 2 dau mut
  (foreach r rds
    (setq lo (apply 'min (mapcar 'car r)) hi (apply 'max (mapcar 'car r)))
    (if (and (< lo -0.05) (> hi 0.05) (or (null w) (> (- hi lo) (+ w 0.001))))
      (setq w (- hi lo) best r)))
  (if best
    (progn
      (setq pt (vl-sort-i best '(lambda (a b) (< (car a) (car b))))
            pt (mapcar '(lambda (i) (nth i best)) pt)
            ym (apply 'min (mapcar 'cadr pt)))
      (repeat 2
        (while (and (> (length pt) 2) (<= (abs (- (cadr (car pt)) (cadr (cadr pt)))) (max 0.015 (* 0.1 (abs (- (car (car pt)) (car (cadr pt)))))))
                    (> (cadr (cadr pt)) (+ ym 0.05)))
          (setq pt (cdr pt)))
        (setq pt (reverse pt)))
      (setq bot (vl-remove-if-not '(lambda (q) (< (abs (- (cadr q) ym)) 0.005)) pt))
      (list (car (car bot)) ym (car (last bot)) ym
            (car (car pt)) (cadr (car pt)) (car (last pt)) (cadr (last pt))))))

(defun PL:MgHSegs (cps sg / res a b)
  ;; doan nam ngang (day ho dao, cho phep nghieng < 10% do ve lech) cua cac polyline cpa ve phia sg -> ((y x-canh-ngoai) ...), x theo tri tuyet doi
  (foreach r cps
    (setq a (car r))
    (foreach b (cdr r)
      (if (and (<= (abs (- (cadr a) (cadr b))) (* 0.1 (abs (- (car a) (car b))))) (> (abs (- (car a) (car b))) 0.05)
               (> (* sg (+ (car a) (car b))) 0.1))
        (setq res (cons (list (min (cadr a) (cadr b)) (max (* sg (car a)) (* sg (car b)))) res)))
      (setq a b)))
  res)

(defun PL:MgLowest (segs / y x)
  ;; day ho thap nhat; nhieu doan cung cao do -> lay canh ngoai cung
  (if segs
    (progn
      (setq y (apply 'min (mapcar 'car segs)))
      (foreach s segs (if (and (< (- (car s) y) 0.02) (or (null x) (> (cadr s) x))) (setq x (cadr s))))
      (list y x))))

(defun PL:MgDayTn (days tns sg / a b c p res)
  ;; giao diem cua net day (mat duoi tam lat mai) voi tn ve phia sg; nhieu giao diem -> lay diem ngoai cung
  (foreach d days
    (setq a (car d))
    (foreach b (cdr d)
      (foreach tn tns
        (setq c (car tn))
        (foreach e (cdr tn)
          (if (and (setq p (inters (list (car a) (cadr a)) (list (car b) (cadr b)) c e T)) (> (* sg (car p)) 0.05)
                   (or (null res) (> (* sg (car p)) (* sg (car res)))))
            (setq res p))
          (setq c e)))
      (setq a b)))
  res)

(defun PL:MgDatum (tn bk tnv zb / v)
  ;; cao do = y + datum: theo dinh tn gan tim nhat, khong co thi theo day BK-TN-TK
  (cond
    ((and tn tnv)
      (setq v (car tn))
      (foreach q tn (if (< (abs (car q)) (abs (car v))) (setq v q)))
      (- tnv (cadr v)))
    ((and bk zb) (- zb (cadr bk)))))

(defun PL:MgCorners (title polys r / tns days sd dap tn cps bk v datum lined yb segs side c note tnv z)
  ;; r = ket qua PL:MgSection -> (8 so/chu "Dap" theo thu tu xbl zbl xbr zbr xtl ztl xtr ztr . ghi chu)
  (setq dap (PL:MgDap) tnv (nth 12 r) note (if (nth 3 r) "" (last r))
        tns (PL:MgPolys title polys "TN") days (PL:MgPolys title polys "DAY")
        tn (apply 'append tns)   ; tn co the bi ve thanh nhieu doan
        cps (PL:MgPolys title polys "CPA")
        bk (PL:MgBk4 (PL:MgPolys title polys "BK-TN-TK"))
        lined (or cps (and (nth 15 r) (> (nth 15 r) 0.0))))
  ;; datum: cao do = y + datum
  (setq datum (PL:MgDatum tn bk tnv (nth 3 r)))
  (if (and bk datum (nth 3 r) (> (abs (- (+ (cadr bk) datum) (nth 3 r))) 0.05))
    (setq note (PL:MgAddNote note (strcat "\U+0110\U+00E1y BK-TN-TK l\U+1EC7ch b\U+1EA3ng " (PL:NumStr (- (+ (cadr bk) datum) (nth 3 r)) 2) " m - ki\U+1EC3m tra cao \U+0111\U+1ED9"))))
  (cond
    ((and lined (null cps))
      (setq c (list dap dap dap dap dap dap dap dap)
            note (PL:MgAddNote note "C\U+00F3 t\U+1EA5m l\U+00E1t nh\U+01B0ng kh\U+00F4ng c\U+00F3 cpa - ki\U+1EC3m tra")))
    ((and lined (null datum))
      (setq note (PL:MgAddNote note "Kh\U+00F4ng quy \U+0111\U+1ED5i \U+0111\U+01B0\U+1EE3c cao \U+0111\U+1ED9 (thi\U+1EBFu tn)")))
    (lined
      ;; duoi day muong = ho chan khay; tren day muong = ho dinh mai
      (setq yb (cond (bk (cadr bk)) ((nth 3 r) (- (nth 3 r) datum))))
      (if (null yb)
        (setq note (PL:MgAddNote note "Kh\U+00F4ng c\U+00F3 cao \U+0111\U+1ED9 \U+0111\U+00E1y m\U+01B0\U+01A1ng - kh\U+00F4ng ph\U+00E2n bi\U+1EC7t \U+0111\U+01B0\U+1EE3c \U+0111\U+00E1y/\U+0111\U+1EC9nh"))
        (progn
          (foreach sg '(-1.0 1.0)
            (setq segs (PL:MgHSegs cps sg))
            (foreach low '(T nil)
              (setq v (PL:MgLowest (vl-remove-if-not '(lambda (s) (if low (<= (car s) yb) (> (car s) yb))) segs)))
              (setq side (cons (if v (list (* sg (cadr v)) (+ (car v) datum)) (list dap dap)) side))))
          ;; side = (dinh-phai day-phai dinh-trai day-trai)
          (setq c (append (nth 3 side) (nth 1 side) (nth 2 side) (nth 0 side)))
          (if (or (= (car c) dap) (= (nth 2 c) dap))
            (setq note (PL:MgAddNote note "Kh\U+00F4ng c\U+00F3 cpa ch\U+00E2n - ki\U+1EC3m tra"))))))
    ((and bk datum)
      (setq c (mapcar '(lambda (z k) (if k (+ z datum) z)) bk '(nil T nil T nil T nil T))))
    ((nth 2 r)
      (setq c (list (nth 2 r) (nth 3 r) (nth 4 r) (nth 5 r) (nth 6 r) (nth 7 r) (nth 8 r) (nth 9 r))
            note (PL:MgAddNote (last r) "Kh\U+00F4ng c\U+00F3 BK-TN-TK - l\U+1EA5y theo b\U+1EA3ng"))))
  ;; dinh thuoc dap -> giao cua net day voi tn
  (if (and c lined datum)
    (foreach sd (list (list -1.0 4 "tr\U+00E1i") (list 1.0 6 "ph\U+1EA3i"))
      (if (= (nth (cadr sd) c) dap)
        (if (setq v (PL:MgDayTn days tns (car sd)))
          (setq z -1
                c (mapcar '(lambda (q) (setq z (1+ z))
                             (cond ((= z (cadr sd)) (car v)) ((= z (1+ (cadr sd))) (+ (cadr v) datum)) (T q))) c)
                note (PL:MgAddNote note (strcat "\U+0110\U+1EC9nh " (caddr sd) " \U+0111\U+1EAFp (giao day - tn)")))
          (setq note (PL:MgAddNote note (strcat "\U+0110\U+1EC9nh " (caddr sd) " \U+0111\U+1EAFp, day kh\U+00F4ng c\U+1EAFt tn - ki\U+1EC3m tra")))))))
  (append (if c c (list nil nil nil nil nil nil nil nil)) (list note)))

(defun PL:MgDao (title polys r / c w)
  ;; -> (coc km xbl zbl xbr zbr xtl ztl xtr ztr Bd Bt zbTK lat note); goc dap = chu "Dap", B de trong
  (setq c (PL:MgCorners title polys r)
        w '(lambda (a b) (if (and (numberp a) (numberp b)) (- b a))))
  (append (list (car r) (cadr r))
          (list (nth 0 c) (nth 1 c) (nth 2 c) (nth 3 c) (nth 4 c) (nth 5 c) (nth 6 c) (nth 7 c))
          (list (apply w (list (nth 0 c) (nth 2 c))) (apply w (list (nth 4 c) (nth 6 c)))
                (nth 3 r) (nth 15 r) (nth 8 c))))

(defun PL:MgCells (row prec)
  ;; 15 o (tru STT) theo thu tu PL:MgHeader; row = ket qua PL:MgDao
  (append (list (if (car row) (car row) "") (if (numberp (cadr row)) (PL:FmtKm (cadr row)) ""))
          (mapcar '(lambda (i / v) (setq v (nth i row)) (if (= (type v) 'STR) v (PL:NumStr v prec))) '(2 3 4 5 6 7 8 9 10 11 12 13))
          (list (if (nth 14 row) (nth 14 row) ""))))

(defun PL:MgPutTable (doc ms pt title header widths rows txtH / lyr tbl nCols nRows c r)
  ;; bang CAD layer PL_BANG_MUONG; rows = cac dong o chu (tru STT), cot cuoi (ghi chu) can trai
  (setq lyr (PL:EnsureLayer doc "PL_BANG_MUONG" 7))
  (setq nCols (length header) nRows (+ (length rows) 2))
  (setq tbl (vl-catch-all-apply 'vla-AddTable (list ms (vlax-3d-point pt) nRows nCols (* txtH 1.8) (* txtH 12.0))))
  (if (vl-catch-all-error-p tbl)
    (prompt "\n[L\U+1ED7i] Kh\U+00F4ng th\U+1EC3 t\U+1EA1o AutoCAD Table.")
    (progn
      (vla-put-Layer tbl lyr)
      (vla-put-RegenerateTableSuppressed tbl :vlax-true)
      (setq c 0)
      (foreach w widths (vla-SetColumnWidth tbl c (* txtH w)) (setq c (1+ c)))
      (vl-catch-all-apply 'vla-put-HorzCellMargin (list tbl (* txtH 0.25)))
      (vl-catch-all-apply 'vla-put-VertCellMargin (list tbl (* txtH 0.25)))
      (setq r 0)
      (repeat nRows (vl-catch-all-apply 'vla-SetRowHeight (list tbl r (* txtH 1.8))) (setq r (1+ r)))
      (vla-SetText tbl 0 0 title)
      (vla-SetCellTextHeight tbl 0 0 txtH)
      (setq c 0)
      (foreach s header
        (vla-SetText tbl 1 c s) (vla-SetCellTextHeight tbl 1 c txtH) (vla-SetCellAlignment tbl 1 c acMiddleCenter)
        (setq c (1+ c)))
      (setq r 2)
      (foreach row rows
        (setq c 0)
        (foreach s (cons (itoa (1- r)) row)
          (vla-SetText tbl r c s) (vla-SetCellTextHeight tbl r c txtH)
          (vla-SetCellAlignment tbl r c (if (= c (1- nCols)) acMiddleLeft acMiddleCenter))
          (setq c (1+ c)))
        (setq r (1+ r)))
      (vla-put-RegenerateTableSuppressed tbl :vlax-false)
      (vla-Update tbl))))

(defun PL:MgKmTitle (s rows)
  (strcat s " - " (PL:KmRangeStr (mapcar '(lambda (x) (list nil nil nil nil nil nil nil (cadr x))) rows))))

(defun PL:MgTable (doc ms pt rows prec txtH)
  (PL:MgPutTable doc ms pt (PL:MgKmTitle "B\U+1EA2NG S\U+1ED0 LI\U+1EC6U \U+0110\U+00C0O M\U+01AF\U+01A0NG" rows) (PL:MgHeader)
    '(6.0 10.0 11.0 12.0 12.0 12.0 12.0 12.0 12.0 12.0 12.0 10.0 10.0 12.0 10.0 30.0)
    (mapcar '(lambda (x) (PL:MgCells x prec)) rows) txtH))

(defun PL:MgPutCsv (dlg name header rows / path lines stt f)
  ;; rows = cac dong o chu (tru STT)
  (setq path (getfiled dlg (strcat (getvar "DWGPREFIX") name) "csv" 1))
  (if path
    (progn
      (setq lines (list "sep=," (PL:JoinComma header)) stt 1)
      (foreach r rows
        (setq lines (append lines (list (strcat (itoa stt) "," (PL:JoinComma r)))) stt (1+ stt)))
      (if (PL:WriteUtf8 path lines)
        (prompt (strcat "\n\U+0110\U+00E3 xu\U+1EA5t CSV: " path))
        (if (setq f (open path "w"))
          (progn (foreach ln lines (write-line ln f)) (close f) (prompt (strcat "\n\U+0110\U+00E3 xu\U+1EA5t CSV: " path)))
          (alert "Kh\U+00F4ng th\U+1EC3 ghi file CSV (c\U+00F3 th\U+1EC3 \U+0111ang m\U+1EDF trong Excel)!"))))))

(defun PL:MgCsv (rows prec)
  (PL:MgPutCsv "L\U+01B0u CSV s\U+1ED1 li\U+1EC7u MCN m\U+01B0\U+01A1ng" (PL:MgCsvName rows "ThongKe_MuongMCN") (PL:MgHeader)
    (mapcar '(lambda (x) (PL:MgCells x prec)) rows)))

;; ---- Chieu dai net day theo coc -----------------------------------------
(defun PL:MgDayHeader ()
  (list "STT" "T\U+00EAn c\U+1ECDc" "Km" "N\U+00E9t day tr\U+00E1i (m)" "N\U+00E9t day ph\U+1EA3i (m)" "T\U+1ED5ng (m)" "Ghi ch\U+00FA"))

(defun PL:MgPolyLen (p / a s)
  (setq a (car p) s 0.0)
  (foreach b (cdr p) (setq s (+ s (distance a b)) a b))
  s)

(defun PL:MgDayLen (title polys r / uniq sd v)
  ;; -> (coc km (cac doan trai) (cac doan phai)), doan dai truoc; net ve trung chi tinh 1 lan
  ;; nil = muong dat (khong co net day, cpa, tam lat)
  (foreach p (PL:MgPolys title polys "DAY")
    (if (not (vl-some '(lambda (q) (or (equal p q 0.005) (equal (reverse p) q 0.005))) uniq)) (setq uniq (cons p uniq))))
  (setq sd '(lambda (sg)
              (setq v (mapcar 'PL:MgPolyLen (vl-remove-if '(lambda (p) (<= (* sg (+ (car (car p)) (car (last p)))) 0.0)) uniq)))
              (mapcar '(lambda (i) (nth i v)) (vl-sort-i v '>))))   ; vl-sort co the bo phan tu trung
  (if (or uniq (and (nth 15 r) (> (nth 15 r) 0.0)) (PL:MgPolys title polys "CPA"))
    (list (car r) (cadr r) (apply sd '(-1.0)) (apply sd '(1.0)))))

(defun PL:MgDayCells (row prec / note a b)
  ;; 6 o (tru STT) theo PL:MgDayHeader
  (setq note "" a (caddr row) b (cadddr row))
  (foreach s (list (list a "Tr\U+00E1i") (list b "Ph\U+1EA3i"))
    (cond
      ((null (car s)) (setq note (PL:MgAddNote note (strcat (cadr s) " kh\U+00F4ng c\U+00F3 n\U+00E9t day - ki\U+1EC3m tra"))))
      ((cdr (car s))
        (setq note (PL:MgAddNote note (strcat (cadr s) " g\U+1ED3m " (itoa (length (car s))) " \U+0111o\U+1EA1n: " (PL:NumStr (car (car s)) prec)
                                              (apply 'strcat (mapcar '(lambda (v) (strcat " + " (PL:NumStr v prec))) (cdr (car s))))))))))
  (list (if (car row) (car row) "") (if (numberp (cadr row)) (PL:FmtKm (cadr row)) "")
        (if a (PL:NumStr (apply '+ a) prec) "") (if b (PL:NumStr (apply '+ b) prec) "")
        (if (or a b) (PL:NumStr (apply '+ (append a b)) prec) "") note))

;; ---- Phan lop dap -------------------------------------------------------
;; Vung dap moi ben = phan nam tren tn, duoi duong bao: net day (mat duoi tam lat) -> mep bo -> taluy DBAO.
;; Tru dam + lot dinh mai (layer 3). Duong chia nam ngang lay moc day lot, cach deu 0.2 xuong duoi (lop duoi cung la phan du);
;; phan tren day lot la 1 lop duy nhat.
(setq PL:MG-HFILL 0.2 PL:MG-HMIN 0.10)

(defun PL:MgIntervals (y0 yt lot / hmin res)
  ;; chia lop bang PL:SliceZone nhu PHANLOP, luon gop lop du < PL:MG-HMIN vao lop ke.
  ;; lot = cao do day lot (nil neu khong co): duoi day lot chia tu tren xuong, tren day lot 1 lop duy nhat
  (setq hmin (- PL:MG-HMIN 1e-4))   ; sai so ve: lop dung 0.10 khong gop
  (cond
    ((null lot) (PL:SliceZone y0 yt PL:MG-HFILL 0 0 hmin ""))
    ((or (> y0 (- lot 0.002)) (and (> yt (+ lot 0.002)) (< (- lot y0) hmin))) (list (list y0 yt "")))
    ((<= yt (+ lot 0.002)) (PL:SliceZone y0 yt PL:MG-HFILL 1 0 hmin ""))
    (T (append (PL:SliceZone y0 lot PL:MG-HFILL 1 0 hmin "") (list (list lot yt ""))))))

(defun PL:MgYat (pls x / a y v)
  ;; tung do lon nhat cua cac polyline tai x (nil = khong phu)
  (foreach p pls
    (setq a (car p))
    (foreach b (cdr p)
      (if (and (<= (min (car a) (car b)) x (max (car a) (car b))) (/= (car a) (car b)))
        (progn
          (setq v (+ (cadr a) (/ (* (- x (car a)) (- (cadr b) (cadr a))) (- (car b) (car a)))))
          (if (or (null y) (> v y)) (setq y v))))
      (setq a b)))
  y)

(defun PL:MgTaluy (days tals / best b d q w)
  ;; cap (day . taluy) khop nhau: dau tren net day cach mep taluy < 0.45, taluy di ra ngoai va khong di len; lay taluy xa nhat
  (foreach dy days
    (setq d (if (> (cadr (car dy)) (cadr (last dy))) (car dy) (last dy)))
    (foreach tl tals
      (setq q (if (< (distance d (car tl)) (distance d (last tl))) tl (reverse tl)) b (last q))
      (if (and (> (car d) 0.05) (< (distance d (car q)) 0.45) (> (car b) (+ (car (car q)) 0.1)) (> (car b) (+ (car d) 0.1))
               (< (cadr b) (+ (cadr (car q)) 0.1)) (or (null w) (> (car b) w)))
        (setq w (car b)
              best (list (if (equal d (car dy)) (reverse dy) dy) q tl)))))
  best)

(defun PL:MgTraps (up tns / xs a c p x0 x1 e t0 t1 u0 u1 cur res)
  ;; cac hinh thang (x0 t0 u0 x1 t1 u1) co duong bao up cao hon tn, gom thanh nhom lien tuc; bo nhom < 0.005 m2
  (setq a (car up))
  (foreach b (cdr up)
    (setq xs (cons (car a) (cons (car b) xs)))
    (foreach tn tns
      (setq c (car tn))
      (foreach q (cdr tn)
        (if (setq p (inters a b c q T)) (setq xs (cons (car p) xs)))
        (if (< (car (car up)) (car q) (car (last up))) (setq xs (cons (car q) xs)))
        (if (< (car (car up)) (car c) (car (last up))) (setq xs (cons (car c) xs)))
        (setq c q)))
    (setq a b))
  (setq xs (vl-sort xs '<) x0 (car xs) e 1e-7)
  (foreach x1 (cdr xs)
    (if (> (- x1 x0) 1e-5)
      (progn
        (setq u0 (PL:MgYat (list up) (+ x0 e)) u1 (PL:MgYat (list up) (- x1 e)) t0 (PL:MgYat tns (+ x0 e)) t1 (PL:MgYat tns (- x1 e)))
        (if (and u0 u1 t0 t1 (> (+ u0 u1) (+ t0 t1 1e-5)))
          (setq cur (cons (list x0 (min t0 u0) u0 x1 (min t1 u1) u1) cur))
          (if cur (setq res (cons cur res) cur nil)))
        (setq x0 x1))))
  (if cur (setq res (cons cur res)))
  (apply 'append
    (vl-remove-if '(lambda (g) (< (apply '+ (mapcar '(lambda (k) (* 0.5 (- (nth 3 k) (car k)) (+ (- (nth 2 k) (cadr k)) (- (nth 5 k) (nth 4 k))))) g)) 0.005)) res)))

(defun PL:MgClip (pts y sg / a res)
  ;; cat da giac loi, giu phan sg*(y diem - y) >= 0
  (setq a (last pts))
  (foreach b pts
    (if (< (* (- (cadr a) y) (- (cadr b) y)) 0.0)
      (setq res (cons (list (+ (car a) (/ (* (- y (cadr a)) (- (car b) (car a))) (- (cadr b) (cadr a)))) y) res)))
    (if (>= (* sg (- (cadr b) y)) 0.0) (setq res (cons b res)))
    (setq a b))
  (reverse res))

(defun PL:MgClipX (pts x sg)
  (mapcar 'reverse (PL:MgClip (mapcar 'reverse pts) x sg)))

(defun PL:MgArea (pts / a s)
  (setq s 0.0 a (last pts))
  (foreach b pts (setq s (+ s (* 0.5 (- (* (car a) (cadr b)) (* (car b) (cadr a))))) a b))
  (abs s))

(defun PL:MgSlab (cells y0 y1 / p s xs)
  ;; -> (y0 y1 gan xa dien-tich) cua phan vung dap giua 2 cao do
  (setq s 0.0)
  (foreach k cells
    (setq p (PL:MgClip (PL:MgClip k y0 1.0) y1 -1.0))
    (if (and (> (length p) 2) (> (PL:MgArea p) 1e-7))
      (setq s (+ s (PL:MgArea p)) xs (append (mapcar 'car p) xs))))
  (if xs (list y0 y1 (apply 'min xs) (apply 'max xs) s)))

(defun PL:MgDamLot (rects d / x0 x1 y0 y1 dam lot)
  ;; dam (cao > rong) va lot (rong > cao) dinh mai: hinh chu nhat layer 3 canh dau tren net day d
  ;; -> (canh ngoai dam, canh ngoai lot, day lot, dinh lot)
  (foreach p rects
    (if (<= 4 (length p) 5)
      (progn
        (setq x0 (apply 'min (mapcar 'car p)) x1 (apply 'max (mapcar 'car p))
              y0 (apply 'min (mapcar 'cadr p)) y1 (apply 'max (mapcar 'cadr p)))
        (if (and (vl-every '(lambda (q) (and (or (equal (car q) x0 0.005) (equal (car q) x1 0.005))
                                             (or (equal (cadr q) y0 0.005) (equal (cadr q) y1 0.005)))) p)
                 (< 0.03 (- x1 x0) 1.0) (< 0.03 (- y1 y0) 1.0)
                 (< (- x0 0.3) (car d) (+ x1 0.3)) (< (- y0 0.3) (cadr d) (+ y1 0.45)))
          (if (> (- y1 y0) (- x1 x0)) (setq dam (list x0 y0 x1 y1)) (setq lot (list x0 y0 x1 y1)))))))
  (if (and dam lot) (list (nth 2 dam) (max (nth 2 dam) (nth 2 lot)) (cadr lot) (nth 3 lot))))

(defun PL:MgCutDam (cells dl / res p)
  ;; bo dam + lot (va mau vun kep giua dam va tam lat): phia trong canh ngoai dam chi giu phan duoi day lot
  (foreach k cells
    (foreach p (list (PL:MgClip (PL:MgClipX k (cadr dl) -1.0) (nth 2 dl) -1.0)
                     (PL:MgClip (PL:MgClipX (PL:MgClipX k (car dl) 1.0) (cadr dl) -1.0) (nth 3 dl) 1.0)
                     (PL:MgClipX k (cadr dl) 1.0))
      (if (and (> (length p) 2) (> (PL:MgArea p) 1e-7)) (setq res (cons p res)))))
  res)

(defun PL:MgFill (title polys sg / mir days tns tals pr up tl dl note cells l lays b v)
  ;; -> (cac lop (y0 y1 gan xa S) tu duoi len, ghi chu, cells); x = khoang cach toi tim phia sg
  (setq mir '(lambda (lay) (mapcar '(lambda (p) (mapcar '(lambda (q) (list (* sg (car q)) (cadr q))) p)) (PL:MgPolys title polys lay)))
        days (apply mir (list "DAY")) tns (apply mir (list "TN")) note "")
  (if (setq pr (PL:MgTaluy days (apply mir (list "DBAO"))))
    nil
    ;; taluy ve nham tren layer tn: net 2 diem noi vao dau tren cua net day, ngoai duong tn chinh
    (if (and (cdr tns) (setq pr (PL:MgTaluy days (vl-remove-if '(lambda (p) (/= (length p) 2)) tns))))
      (setq tns (vl-remove (caddr pr) tns) note "taluy \U+0111\U+1EAFp v\U+1EBD tr\U+00EAn layer tn")))
  (if (null pr)
    (list nil "")
    (progn
      (setq tl (last (car pr)) up (car pr) dl (PL:MgDamLot (apply mir (list "3")) tl))
      (setq b (car (cadr pr)))
      ;; mep taluy trung x (hoac lui nhe) voi dau net day: day ra 2e-5 de giu canh dung
      (if (<= (car b) (+ (car tl) 2e-5)) (setq b (list (+ (car tl) 2e-5) (cadr b))))
      (setq up (append up (list b)))
      (foreach q (cdr (cadr pr)) (if (> (car q) (+ (car (last up)) 1e-6)) (setq up (append up (list q)))))
      (setq cells (mapcar '(lambda (k) (list (list (car k) (cadr k)) (list (nth 3 k) (nth 4 k)) (list (nth 3 k) (nth 5 k)) (list (car k) (nth 2 k))))
                          (PL:MgTraps up tns)))
      (if (and cells dl) (setq cells (PL:MgCutDam cells dl)))
      (if cells
        (progn
          (setq b (last up) v (PL:MgYat tns (- (car b) 1e-6)))
          (if (or (null v) (> (- (cadr b) v) 0.05)) (setq note (PL:MgAddNote note "ch\U+00E2n taluy \U+0111\U+1EAFp ch\U+01B0a ch\U+1EA1m tn")))
          (setq b (car up) v (PL:MgYat tns (+ (car b) 1e-6)))
          (if (or (null v) (> (- (cadr b) v) 0.05)) (setq note (PL:MgAddNote note "ch\U+00E2n n\U+00E9t day cao h\U+01A1n tn")))
          (if (null dl) (setq note (PL:MgAddNote note "kh\U+00F4ng th\U+1EA5y d\U+1EA7m/l\U+00F3t \U+0111\U+1EC9nh m\U+00E1i, chia t\U+1EEB \U+0111\U+00E1y l\U+00EAn")))
          (setq l (mapcar 'cadr (apply 'append cells)))
          (foreach v (PL:MgIntervals (apply 'min l) (apply 'max l) (if dl (nth 2 dl)))
            (if (setq l (PL:MgSlab cells (car v) (cadr v))) (setq lays (cons l lays))))))
      (list (reverse lays) note cells))))

(defun PL:MgFillRows (title r lays sg datum / i)
  ;; cung cau truc dong voi PHANLOP; cao do = mat tren cua lop
  (setq i 0)
  (mapcar '(lambda (l / z)
             (setq i (1+ i) z (if datum (+ (cadr l) datum)))
             (list "" (strcat "\U+0110\U+1EAFp L" (itoa i)) "" (car l) (cadr l) (- (cadr l) (car l)) (last l) (cadr r)
                   (if (< sg 0) "Tr\U+00E1i" "Ph\U+1EA3i") (nth 2 l) (nth 3 l) (- (nth 3 l) (nth 2 l)) z z (if (car r) (car r) "")))
          lays))

(defun PL:MgLevel (cells y / p res)
  ;; cac doan (gan xa) cua vung dap tai cao do y, noi cac hinh thang lien nhau
  (foreach k (vl-sort cells '(lambda (a b) (< (apply 'min (mapcar 'car a)) (apply 'min (mapcar 'car b)))))
    (setq p (mapcar 'car (vl-remove-if-not '(lambda (q) (equal (cadr q) y 1e-6))
              (PL:MgClip k y 1.0))))
    (if (and p (> (- (apply 'max p) (apply 'min p)) 1e-5))
      (if (and res (< (- (apply 'min p) (cadr (car res))) 1e-3))
        (setq res (cons (list (car (car res)) (max (cadr (car res)) (apply 'max p))) (cdr res)))
        (setq res (cons (list (apply 'min p) (apply 'max p)) res)))))
  (reverse res))

(defun PL:MgFillDraw (title fill sg / x0 y0 i h w y x)
  ;; duong chia giua cac lop + ten lop
  (setq x0 (car (cadr title)) y0 (cadr (cadr title)) i 0)
  (foreach l (car fill)
    (setq i (1+ i) h (- (cadr l) (car l)) w nil)
    (if (< i (length (car fill)))
      (foreach v (PL:MgLevel (caddr fill) (cadr l))
        (entmake (list '(0 . "LINE") '(8 . "PL_MG_DUONG_CHIA") (list 10 (+ x0 (* sg (car v))) (+ y0 (cadr l)) 0.0)
                       (list 11 (+ x0 (* sg (cadr v))) (+ y0 (cadr l)) 0.0)))))
    (setq y (* 0.5 (+ (car l) (cadr l))))
    (foreach v (PL:MgLevel (caddr fill) y) (if (or (null w) (> (- (cadr v) (car v)) (- (cadr w) (car w)))) (setq w v)))
    (if w
      (progn
        (setq x (+ x0 (* sg 0.5 (+ (car w) (cadr w)))) y (+ y0 y))
        (entmake (list '(0 . "TEXT") '(8 . "PL_MG_TEXT") (list 10 x y 0.0) (list 11 x y 0.0)
                       (cons 40 (min (PL:GetCfg "txt_h") (* 0.6 h))) (cons 1 (strcat "L" (itoa i)))
                       (cons 7 (PL:AdStyle)) '(72 . 1) '(73 . 2)))))))

(defun PL:MgFillClear (titles / ss i p)
  ;; xoa duong chia / ten lop cu, chi trong cac mat cat dang lam lai
  (setq i 0 ss (ssget "_X" '((8 . "PL_MG_DUONG_CHIA,PL_MG_TEXT") (410 . "Model"))))
  (while (and ss (< i (sslength ss)))
    (setq p (cdr (assoc 10 (entget (ssname ss i)))))
    (if (vl-some '(lambda (a) (and (< (abs (- (car p) (car (cadr a)))) 10.5) (< -12.0 (- (cadr p) (cadr (cadr a))) 2.0))) titles)
      (entdel (ssname ss i)))
    (setq i (1+ i))))

(defun PL:MgFillSec (title polys r / fills datum rows tot note)
  ;; ca 2 ben cua 1 mat cat -> (cac dong, ghi chu, ((sg fill) ...))
  (setq datum (PL:MgDatum (apply 'append (PL:MgPolys title polys "TN")) (PL:MgBk4 (PL:MgPolys title polys "BK-TN-TK")) (nth 12 r) (nth 3 r))
        note "" tot 0.0)
  (foreach sg '(-1.0 1.0)
    (setq fills (cons (list sg (PL:MgFill title polys sg)) fills)
          rows (append rows (PL:MgFillRows title r (car (cadr (car fills))) sg datum)))
    (if (/= (cadr (cadr (car fills))) "")
      (setq note (PL:MgAddNote note (strcat "\U+0110\U+1EAFp " (if (< sg 0) "tr\U+00E1i" "ph\U+1EA3i") ": " (cadr (cadr (car fills))))))))
  (foreach q rows (setq tot (+ tot (nth 6 q))))
  (cond
    ((and (null rows) (nth 14 r) (> (nth 14 r) 0.0))
      (setq note (PL:MgAddNote note (strcat "S. \U+0111\U+1EAFp b\U+1EA3ng " (PL:NumStr (nth 14 r) 2) " nh\U+01B0ng kh\U+00F4ng kh\U+00E9p \U+0111\U+01B0\U+1EE3c v\U+00F9ng \U+0111\U+1EAFp - ki\U+1EC3m tra"))))
    ((and rows (> (abs (- tot (if (nth 14 r) (nth 14 r) 0.0))) (max 0.03 (* 0.03 tot))))
      (setq note (PL:MgAddNote note (strcat "S. \U+0111\U+1EAFp ph\U+00E2n l\U+1EDBp " (PL:NumStr tot 2) " kh\U+00E1c b\U+1EA3ng " (PL:NumStr (if (nth 14 r) (nth 14 r) 0.0) 2) " - ki\U+1EC3m tra")))))
  (list rows note fills))

;; Hop thoai PLMUONG (muong_dlg trong PhanLop.dcl; thieu file -> tao DCL tam)
(defun PL:WriteMuongDCL (path)
  (PL:WriteUtf8 path
    '("muong_dlg : dialog {"
      "  label = \"S\U+1ED0 LI\U+1EC6U M\U+1EB6T C\U+1EAET M\U+01AF\U+01A0NG\";"
      "  : boxed_column {"
      "    label = \"T\U+00F9y ch\U+1ECDn\";"
      "    : toggle { key = \"mg_table\"; label = \"Ch\U+00E8n b\U+1EA3ng th\U+1ED1ng k\U+00EA CAD\"; }"
      "    : toggle { key = \"mg_csv\"; label = \"Xu\U+1EA5t file CSV/Excel\"; }"
      "    : toggle { key = \"mg_fill\"; label = \"Xu\U+1EA5t ph\U+00E2n l\U+1EDBp \U+0111\U+1EAFp (\U+0111\U+01B0\U+1EDDng chia, b\U+1EA3ng, CSV)\"; }"
      "    : toggle { key = \"mg_day\"; label = \"Xu\U+1EA5t chi\U+1EC1u d\U+00E0i n\U+00E9t day theo c\U+1ECDc (b\U+1EA3ng, CSV)\"; }"
      "    : edit_box { key = \"prec\"; label = \"S\U+1ED1 ch\U+1EEF s\U+1ED1 th\U+1EADp ph\U+00E2n:\"; edit_width = 6; }"
      "    : edit_box { key = \"txt_h\"; label = \"Chi\U+1EC1u cao ch\U+1EEF b\U+1EA3ng:\"; edit_width = 8; }"
      "  }"
      "  spacer;"
      "  : row { fixed_width = true; alignment = centered;"
      "    : button { key = \"accept\"; label = \"  TI\U+1EBEP T\U+1EE4C (OK)  \"; is_default = true; width = 18; }"
      "    : button { key = \"cancel\"; label = \"H\U+1EE7y b\U+1ECF\"; is_cancel = true; width = 12; }"
      "  }"
      "}")))

(defun PL:ShowMuongDialog (/ dclPath dclId res prec txth)
  (setq dclPath (findfile "PhanLop.dcl"))
  (setq dclId (if dclPath (load_dialog dclPath) -1))
  (if (or (< dclId 0) (not (new_dialog "muong_dlg" dclId)))
    (progn
      (if (>= dclId 0) (unload_dialog dclId))
      (setq dclPath (strcat (getvar "TEMPPREFIX") "PhanLop_muong.dcl"))
      (PL:WriteMuongDCL dclPath)
      (setq dclId (load_dialog dclPath))
      (if (not (new_dialog "muong_dlg" dclId))
        (progn (alert "Kh\U+00F4ng th\U+1EC3 m\U+1EDF h\U+1ED9p tho\U+1EA1i S\U+1ED1 li\U+1EC7u m\U+01B0\U+01A1ng!") (setq dclId nil)))))
  (if (null dclId)
    (setq res 0)
    (progn
      (set_tile "mg_table" (itoa (PL:GetCfg "mg_table")))
      (set_tile "mg_csv"   (itoa (PL:GetCfg "mg_csv")))
      (set_tile "mg_fill"  (itoa (PL:GetCfg "mg_fill")))
      (set_tile "mg_day"   (itoa (PL:GetCfg "mg_day")))
      (set_tile "prec"     (itoa (PL:GetCfg "prec")))
      (set_tile "txt_h"    (rtos (PL:GetCfg "txt_h") 2 4))
      (action_tile "accept"
        (strcat "(PL:SetCfg \"mg_table\" (atoi (get_tile \"mg_table\")))"
                "(PL:SetCfg \"mg_csv\" (atoi (get_tile \"mg_csv\")))"
                "(PL:SetCfg \"mg_fill\" (atoi (get_tile \"mg_fill\")))"
                "(PL:SetCfg \"mg_day\" (atoi (get_tile \"mg_day\")))"
                "(setq prec (atoi (get_tile \"prec\")) txth (atof (get_tile \"txt_h\")))"
                "(PL:SetCfg \"prec\" (max 0 (min 6 prec)))"
                "(PL:SetCfg \"txt_h\" (if (> txth 0.0) txth 0.2))"
                "(PL:SaveConfigToEnv)(done_dialog 1)"))
      (action_tile "cancel" "(done_dialog 0)")
      (setq res (start_dialog))
      (unload_dialog dclId)))
  (= res 1))

(defun C:PLMUONG (/ doc ms ss items polys r titles rows prec txtH insPt dup fl d fillRows dayRows tot
                    *PL:TBLTITLE* *PL:TBLLAYER* *PL:TBLSTYLE* *PL:CSVNAME* *error*)
  (vl-load-com)
  (if (null *PL:CFG*) (PL:LoadConfigFromEnv))
  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object)) ms (vla-get-ModelSpace doc))
  (defun *error* (msg)
    (if (and msg (not (wcmatch (strcase msg) "*BREAK*,*CANCEL*,*EXIT*")))
      (prompt (strcat "\n[PL Error]: " msg)))
    (PL:EndSys doc)
    (princ))
  (if (PL:ShowMuongDialog)
    (progn
      (prompt "\nQu\U+00E9t ch\U+1ECDn v\U+00F9ng c\U+00E1c m\U+1EB7t c\U+1EAFt ngang m\U+01B0\U+01A1ng (text t\U+00EAn c\U+1ECDc + b\U+1EA3ng cao \U+0111\U+1ED9): ")
      (setq ss (ssget '((-4 . "<OR")
                          (-4 . "<AND") (0 . "TEXT,MTEXT") (-4 . "<NOT") (8 . "PL_*") (-4 . "NOT>") (-4 . "AND>")
                          (-4 . "<AND") (0 . "LWPOLYLINE") (8 . "cpa,tn,BK-TN-TK,day,DBAO,BK-BANG TN-TEXT,3") (-4 . "AND>")
                          (-4 . "<AND") (0 . "LINE") (8 . "day,DBAO,BK-TN-TK,BK-BANG TN-TEXT") (-4 . "AND>")
                         (-4 . "OR>"))))))
  (if ss
    (progn
      (PL:BeginSys doc)
      (setq prec (PL:GetCfg "prec") txtH (PL:GetCfg "txt_h"))
      (setq items (PL:MgItems ss))
      (foreach it items
        (if (= (car it) 0)
          (progn
            (setq dup nil)
            (foreach t1 titles (if (< (distance (cadr t1) (cadr it)) 1.0) (setq dup T)))
            (if (not dup) (setq titles (cons it titles))))))
      (setq polys (vl-remove-if-not '(lambda (it) (= (car it) 3)) items))
      (setq items (vl-remove-if '(lambda (it) (member (car it) '(0 3))) items))
      (prompt (strcat "\nT\U+00ECm th\U+1EA5y " (itoa (length titles)) " m\U+1EB7t c\U+1EAFt."))
      (if (= (PL:GetCfg "mg_fill") 1)
        (progn
          (PL:EnsureLayer doc "PL_MG_DUONG_CHIA" 30) (PL:EnsureLayer doc "PL_MG_TEXT" 2)
          (PL:MgFillClear titles)))
      (foreach t1 titles
        (setq r (PL:MgSection t1 items))
        (setq d (PL:MgDao t1 polys r) fl (if (= (PL:GetCfg "mg_fill") 1) (PL:MgFillSec t1 polys r) (list nil "" nil)))
        (if (/= (cadr fl) "") (setq d (append (reverse (cdr (reverse d))) (list (PL:MgAddNote (last d) (cadr fl))))))
        (setq rows (cons d rows) fillRows (append (reverse (car fl)) fillRows))
        (if (and (= (PL:GetCfg "mg_day") 1) (setq d (PL:MgDayLen t1 polys r))) (setq dayRows (cons d dayRows)))
        (foreach q (caddr fl) (PL:MgFillDraw t1 (cadr q) (car q))))
      (setq rows (vl-sort rows '(lambda (a b) (< (cadr a) (cadr b)))))
      (if rows
        (progn
          (setq *PL:LASTROWS* rows)
          (prompt (strcat "\n==> " (itoa (length rows)) " d\U+00F2ng k\U+1EBFt qu\U+1EA3, "
                          (itoa (length (vl-remove-if '(lambda (r) (= (last r) "")) rows)))
                          " m\U+1EB7t c\U+1EAFt c\U+00F3 ghi ch\U+00FA (xem c\U+1ED9t Ghi ch\U+00FA)."))
          (if *PL:OLD_OSMODE* (setvar "OSMODE" *PL:OLD_OSMODE*))
          (if (= (PL:GetCfg "mg_table") 1)
            (progn
              (setq insPt (getpoint "\nCh\U+1ECDn \U+0111i\U+1EC3m \U+0111\U+1EB7t b\U+1EA3ng (Enter \U+0111\U+1EC3 b\U+1ECF qua): "))
              (setvar "OSMODE" 0)
              (if insPt (PL:MgTable doc ms insPt rows prec txtH))))
          (if (= (PL:GetCfg "mg_csv") 1) (PL:MgCsv rows prec))
          (if dayRows
            (progn
              (setq dayRows (vl-sort dayRows '(lambda (a b) (< (cadr a) (cadr b)))))
              (prompt (strcat "\n==> Chi\U+1EC1u d\U+00E0i n\U+00E9t day: " (itoa (length dayRows)) " c\U+1ECDc."))
              (if (= (PL:GetCfg "mg_table") 1)
                (progn
                  (if *PL:OLD_OSMODE* (setvar "OSMODE" *PL:OLD_OSMODE*))
                  (setq insPt (getpoint "\nCh\U+1ECDn \U+0111i\U+1EC3m \U+0111\U+1EB7t b\U+1EA3ng chi\U+1EC1u d\U+00E0i n\U+00E9t day (Enter \U+0111\U+1EC3 b\U+1ECF qua): "))
                  (setvar "OSMODE" 0)
                  (if insPt
                    (PL:MgPutTable doc ms insPt (PL:MgKmTitle "B\U+1EA2NG CHI\U+1EC0U D\U+00C0I N\U+00C9T DAY" dayRows) (PL:MgDayHeader)
                      '(6.0 10.0 11.0 12.0 12.0 12.0 36.0) (mapcar '(lambda (x) (PL:MgDayCells x prec)) dayRows) txtH))))
              (if (= (PL:GetCfg "mg_csv") 1)
                (PL:MgPutCsv "L\U+01B0u CSV chi\U+1EC1u d\U+00E0i n\U+00E9t day" (PL:MgCsvName dayRows "ThongKe_DayMuong") (PL:MgDayHeader)
                  (mapcar '(lambda (x) (PL:MgDayCells x prec)) dayRows)))))
          (setq fillRows (PL:SortByKm (reverse fillRows)))
          (if fillRows
            (progn
              (setq tot 0.0)
              (foreach q fillRows (setq tot (+ tot (nth 6 q))))
              (prompt (strcat "\n==> Ph\U+00E2n l\U+1EDBp \U+0111\U+1EAFp: " (itoa (length fillRows)) " l\U+1EDBp, t\U+1ED5ng " (rtos tot 2 prec) " m2."))
              (setq *PL:TBLTITLE* "B\U+1EA2NG TH\U+1ED0NG K\U+00CA PH\U+00C2N L\U+1EDAP \U+0110\U+1EAEP M\U+01AF\U+01A0NG" *PL:TBLLAYER* "PL_MG_BANG"
                    *PL:TBLSTYLE* (PL:AdStyle) *PL:CSVNAME* "ThongKe_DapMuong")
              (if (= (PL:GetCfg "mg_table") 1)
                (progn
                  (if *PL:OLD_OSMODE* (setvar "OSMODE" *PL:OLD_OSMODE*))
                  (setq insPt (getpoint "\nCh\U+1ECDn \U+0111i\U+1EC3m \U+0111\U+1EB7t b\U+1EA3ng ph\U+00E2n l\U+1EDBp \U+0111\U+1EAFp (Enter \U+0111\U+1EC3 b\U+1ECF qua): "))
                  (setvar "OSMODE" 0)
                  (if insPt (PL:InsertCADTable doc ms insPt fillRows prec txtH))))
              (if (= (PL:GetCfg "mg_csv") 1) (PL:ExportCSV fillRows prec)))))
        (prompt "\nKh\U+00F4ng t\U+00ECm th\U+1EA5y m\U+1EB7t c\U+1EAFt n\U+00E0o (c\U+1EA7n text \"C\U+1ECDc: ...\\PKm: ...\")."))
      (PL:EndSys doc)))
  (princ))

;;; ----------------------------------------------------------------------------
;;; CAP NHAT TU GITHUB (PLUPDATE) - phan mang nam trong PhanLopUpdate.ps1
;;; ----------------------------------------------------------------------------
;; "2.10.0" -> (2 10 0); khong dung dang so.so.so -> nil
(defun PL:VerParse (s / res p ok)
  (setq ok (and (= (type s) 'STR) (/= s "") (= (vl-string-trim "0123456789." s) "")))
  (while (and ok s)
    (setq p (vl-string-search "." s))
    (if (= (if p (substr s 1 p) s) "") (setq ok nil))
    (setq res (cons (atoi (if p (substr s 1 p) s)) res)
          s   (if p (substr s (+ p 2)))))
  (if (and ok (= (length res) 3)) (reverse res)))

(defun PL:VerNewer (a b / r)
  (setq a (PL:VerParse a) b (PL:VerParse b))
  (if (and a b)
    (progn
      (while (and a (= (car a) (car b))) (setq a (cdr a) b (cdr b)))
      (setq r (and a (> (car a) (car b))))))
  r)

;; Phien ban moi nhat do lan kiem tra ngam gan nhat ghi lai (nil neu chua co)
(defun PL:UpdLatest (/ d f s)
  (if (and (setq d (getenv "LOCALAPPDATA")) (setq f (open (strcat d "\\PhanLop\\latest.txt") "r")))
    (progn (setq s (read-line f)) (close f)))
  (if (PL:VerParse s) s))

;; Chay PhanLopUpdate.ps1 an, khong cho. Chi dung duong dan cai dat co dinh (khong findfile theo
;; ten: AutoCAD tim ca trong thu muc ban ve, file la dat o do se bi chay). Tra ve T neu goi duoc.
(defun PL:UpdRun (action / rel sh r)
  (setq rel "\\Autodesk\\ApplicationPlugins\\PhanLop.bundle\\Contents\\PhanLopUpdate.ps1")
  (if (and (getenv "APPDATA") (findfile (strcat (getenv "APPDATA") rel)))
    (progn
      (setq sh (vl-catch-all-apply 'vlax-create-object '("WScript.Shell")))
      (if (and sh (not (vl-catch-all-error-p sh)))
        (progn
          (setq r (vl-catch-all-apply 'vlax-invoke-method
                    (list sh 'Run
                      (strcat "\"%SystemRoot%\\System32\\WindowsPowerShell\\v1.0\\powershell.exe\" -NoProfile -ExecutionPolicy Bypass -STA -File \"%APPDATA%"
                              rel "\" -Action " action " -Current " *PL:VER*)
                      0 :vlax-false)))
          (vlax-release-object sh)
          (not (vl-catch-all-error-p r)))))))

;; Khi nap: bao neu da biet co ban moi; kiem tra ngam toi da 1 lan/ngay
(defun PL:UpdStartup (/ v day)
  (setq v (PL:UpdLatest) day (itoa (fix (getvar "CDATE"))))
  (if (PL:VerNewer v *PL:VER*)
    (prompt (strcat "\n \U+0110\U+00E3 c\U+00F3 b\U+1EA3n PhanLop " v " (\U+0111ang d\U+00F9ng " *PL:VER* "). G\U+00F5 PLUPDATE \U+0111\U+1EC3 c\U+1EADp nh\U+1EADt.")))
  (if (and (/= (getenv "PL_UPD_DAY") day) (PL:UpdRun "check")) (setenv "PL_UPD_DAY" day)))

(defun C:PLUPDATE ()
  (prompt
    (if (PL:UpdRun "update")
      "\n\U+0110ang ki\U+1EC3m tra b\U+1EA3n m\U+1EDBi, k\U+1EBFt qu\U+1EA3 hi\U+1EC7n trong c\U+1EEDa s\U+1ED5 ri\U+00EAng..."
      "\nKh\U+00F4ng ch\U+1EA1y \U+0111\U+01B0\U+1EE3c tr\U+00ECnh c\U+1EADp nh\U+1EADt (ch\U+1EC9 d\U+00F9ng \U+0111\U+01B0\U+1EE3c v\U+1EDBi b\U+1EA3n c\U+00E0i b\U+1EB1ng Setup). T\U+1EA3i tay t\U+1EA1i https://github.com/TaoLaoVN/PL-CAD/releases/latest"))
  (princ))

;;; ----------------------------------------------------------------------------
;;; TIN CAY THU MUC CAI (PLTRUST): %APPDATA% khong duoc AutoCAD tu tin cay nen SECURELOAD hoi moi ban ve.
;;; Chi them khi nguoi dung dong y.
;;; ----------------------------------------------------------------------------
(defun PL:TrustDir (/ d)
  (setq d (strcat (if (getenv "APPDATA") (getenv "APPDATA") "") "\\Autodesk\\ApplicationPlugins\\PhanLop.bundle\\Contents"))
  (if (findfile (strcat d "\\PhanLop.lsp")) d))

(defun PL:TrustHas (paths dir / p one res)
  ;; "x\..." = x va moi thu muc con
  (setq dir (strcase dir) paths (strcase (vl-string-translate "/" "\\" paths)))
  (while paths
    (setq p (vl-string-search ";" paths)
          one (vl-string-trim " " (if p (substr paths 1 p) paths))
          paths (if p (substr paths (+ p 2))))
    (if (and (> (strlen one) 4) (= (substr one (- (strlen one) 3)) "\\..."))
      (if (= (vl-string-search (substr one 1 (- (strlen one) 3)) (strcat dir "\\")) 0) (setq res T))
      (if (= (vl-string-right-trim "\\" one) dir) (setq res T))))
  res)

(defun PL:TrustAdd (paths dir)
  (setq paths (vl-string-trim "; " paths))
  (if (= paths "") dir (strcat paths ";" dir)))

;; Hoi co / khong -> 6 = co, 7 = khong, nil = khong hien duoc
(defun PL:TrustAsk (dir / sh r)
  (setq sh (vl-catch-all-apply 'vlax-create-object '("WScript.Shell")))
  (if (and sh (not (vl-catch-all-error-p sh)))
    (progn
      (setq r (vl-catch-all-apply 'vlax-invoke-method
                (list sh 'Popup (strcat "AutoCAD h\U+1ECFi n\U+1EA1p PhanLop m\U+1ED7i l\U+1EA7n m\U+1EDF b\U+1EA3n v\U+1EBD v\U+00EC th\U+01B0 m\U+1EE5c c\U+00E0i ch\U+01B0a \U+0111\U+01B0\U+1EE3c tin c\U+1EADy. Th\U+00EAm th\U+01B0 m\U+1EE5c n\U+00E0y v\U+00E0o danh s\U+00E1ch tin c\U+1EADy (TRUSTEDPATHS)?\n\n" dir "\n\nL\U+01B0u \U+00FD: sau \U+0111\U+00F3 m\U+1ECDi file LISP trong \U+0111\U+00FAng th\U+01B0 m\U+1EE5c n\U+00E0y \U+0111\U+01B0\U+1EE3c n\U+1EA1p m\U+00E0 kh\U+00F4ng h\U+1ECFi. C\U+00E1c th\U+01B0 m\U+1EE5c kh\U+00E1c kh\U+00F4ng \U+0111\U+1ED5i. \U+0110\U+1ED5i \U+00FD th\U+00EC g\U+00F5 PLTRUST, ho\U+1EB7c g\U+1EE1 trong OPTIONS > Files > Trusted Locations.") 0 "PhanLop" 4132)))
      (vlax-release-object sh)
      (if (member r '(6 7)) r))))

(defun PL:TrustApply (dir)
  (vl-catch-all-apply 'setvar (list "TRUSTEDPATHS" (PL:TrustAdd (getvar "TRUSTEDPATHS") dir)))
  (prompt (if (PL:TrustHas (getvar "TRUSTEDPATHS") dir) "\n\U+0110\U+00E3 th\U+00EAm th\U+01B0 m\U+1EE5c PhanLop v\U+00E0o danh s\U+00E1ch tin c\U+1EADy." "\nKh\U+00F4ng th\U+00EAm \U+0111\U+01B0\U+1EE3c (c\U+00F3 th\U+1EC3 TRUSTEDPATHS b\U+1ECB qu\U+1EA3n tr\U+1ECB vi\U+00EAn kh\U+00F3a).")))

;; Khi nap: hoi dung 1 lan neu AutoCAD dang canh bao va thu muc chua duoc tin cay
(defun PL:TrustStartup (/ dir r)
  (if (and (/= (getvar "SECURELOAD") 0) (/= (getenv "PL_TRUST_ASKED") "1")
           (setq dir (PL:TrustDir)) (not (PL:TrustHas (getvar "TRUSTEDPATHS") dir))
           (setq r (PL:TrustAsk dir)))
    (progn (setenv "PL_TRUST_ASKED" "1") (if (= r 6) (PL:TrustApply dir)))))

(defun C:PLTRUST (/ dir)
  (cond
    ((null (setq dir (PL:TrustDir))) (prompt "\nKh\U+00F4ng t\U+00ECm th\U+1EA5y b\U+1EA3n PhanLop c\U+00E0i b\U+1EB1ng Setup."))
    ((PL:TrustHas (getvar "TRUSTEDPATHS") dir) (prompt "\nTh\U+01B0 m\U+1EE5c PhanLop \U+0111\U+00E3 \U+0111\U+01B0\U+1EE3c tin c\U+1EADy."))
    ((= (PL:TrustAsk dir) 6) (PL:TrustApply dir)))
  (princ))

(prompt "\n==================================================================")
(prompt (strcat "\n \U+0110\U+00E3 t\U+1EA3i Lisp Ph\U+00E2n L\U+1EDBp \U+0110\U+1EA5t \U+0110\U+1EAFp Chuy\U+00EAn Nghi\U+1EC7p v" *PL:VER*))
(prompt "\n L\U+1EC7nh: PHANLOP (ho\U+1EB7c PLP) | Ch\U+1EA1y nhanh: PLQ | M\U+1EB7c \U+0111\U+1ECBnh: PLRESET | S\U+1ED1 li\U+1EC7u m\U+01B0\U+01A1ng: PLMUONG | C\U+1EADp nh\U+1EADt: PLUPDATE")
(prompt "\n==================================================================")
(vl-catch-all-apply 'PL:UpdStartup nil)
(vl-catch-all-apply 'PL:TrustStartup nil)
(princ)
