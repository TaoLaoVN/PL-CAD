// ============================================================================
// PhanLop.dcl - Hộp thoại cấu hình Lisp Phân Lớp Đắp Nền Đường / Hố Móng
// ============================================================================

phanlop_dlg : dialog {
    label = "PHÂN LỚP ĐẤT ĐẮP CHUYÊN NGHIỆP (K95 / K98) - v2.7.0";
    spacer;

    : row {
        // --- COT TRAI: THONG SO CHIA LOP ---
        : boxed_column {
            label = "1. Thông số phân lớp";
            width = 38;

            : popup_list {
                key = "mcn_type";
                label = "MCN điển hình:";
                list = "Tự động theo Km (đọc text đã chọn)\nLoại 1 (Hbv<=15cm)\nLoại 2 (Hbv 15~65cm)\nLoại 3 (nền đất yếu, cát K90)\nLoại 4 (Hbv>65cm)\nLoại 5 (bất đối xứng)\nSiêu cao loại 1\nSiêu cao loại 2\nKhông áp dụng MCN (dùng thông số hộp thoại)";
                edit_width = 30;
            }

            : radio_row {
                key = "mode_k";
                label = "Chế độ chia:";
                : radio_button {
                    key = "mode_uniform";
                    label = "Lớp đều";
                }
                : radio_button {
                    key = "mode_k98_k95";
                    label = "K98 + K95";
                }
            }

            : edit_box {
                key = "h_k95";
                label = "Chiều dày lớp thường / K95 (m):";
                edit_width = 10;
            }
            : edit_box {
                key = "total_k98";
                label = "Tổng chiều dày khu K98 đỉnh (m):";
                edit_width = 10;
            }
            : edit_box {
                key = "h_k98";
                label = "Chiều dày mỗi lớp K98 (m):";
                edit_width = 10;
            }

            spacer_0;

            : popup_list {
                key = "dir_mode";
                label = "Hướng chia:";
                list = "Từ dưới lên (Bottom-Up)\nTừ trên xuống (Top-Down)";
                edit_width = 24;
            }
            : popup_list {
                key = "rem_mode";
                label = "Xử lý lớp lẻ:";
                list = "Gộp vào lớp kề nếu < Hmin\nGiữ nguyên tất cả lớp lẻ\nChia đều chiều dày các lớp";
                edit_width = 24;
            }
            : edit_box {
                key = "h_min";
                label = "Chiều dày tối thiểu Hmin (m):";
                edit_width = 10;
            }
        }

        // --- COT PHAI: DON VI, HIEN THI & XUAT ---
        : boxed_column {
            label = "2. Đơn vị, Ghi chú & Xuất dữ liệu";
            width = 40;

            : row {
                : popup_list {
                    key = "unit_mode";
                    label = "Đơn vị vẽ:";
                    list = "Mét (1 unit = 1m)\nMilimét (1000 unit = 1m)\nCentimét (100 unit = 1m)";
                    edit_width = 18;
                }
                : edit_box {
                    key = "prec";
                    label = "Số lẻ:";
                    edit_width = 4;
                }
            }

            : edit_box {
                key = "prefix";
                label = "Tiền tố tên lớp:";
                edit_width = 14;
            }
            : edit_box {
                key = "txt_h";
                label = "Chiều cao chữ (theo đơn vị vẽ):";
                edit_width = 10;
            }

            : popup_list {
                key = "label_fmt";
                label = "Kiểu ghi chú:";
                list = "Tên lớp + Diện tích (VD: Lớp 1 - S=4.50m2)\nChỉ tên lớp (VD: Lớp 1)\nTên + K + Diện tích (VD: L1 [K95] S=4.50)\nKhông ghi chú\nTên + Chiều dày (VD: Lớp 1 - d=0.25m)\nTên + Bề rộng (VD: Lớp 1 - B=6.50m)\nTên + Khoảng cách tới tim (VD: Lớp 1 - T 0.0~3.2 / P 0.0~3.3)";
                edit_width = 24;
            }

            : toggle {
                key = "num_per_k";
                label = "Đánh số lớp riêng theo từng loại độ chặt";
            }

            : toggle {
                key = "num_top_down";
                label = "Đánh số thứ tự từ trên xuống";
            }

            spacer_0;

            : row {
                : toggle {
                    key = "draw_line";
                    label = "Vẽ đường chia";
                }
                : toggle {
                    key = "draw_bnd";
                    label = "Tạo Polyline lớp";
                }
            }
            : row {
                : toggle {
                    key = "draw_hatch";
                    label = "Tô Hatch xen kẽ";
                }
                : popup_list {
                    key = "hatch_pat";
                    label = "Mẫu:";
                    list = "ANSI31\nANSI37\nSOLID\nNET";
                    edit_width = 10;
                }
            }
            : edit_box {
                key = "hatch_scl";
                label = "Tỷ lệ Hatch:";
                edit_width = 10;
            }
            : row {
                : toggle {
                    key = "out_table";
                    label = "Chèn bảng thống kê CAD";
                }
                : toggle {
                    key = "out_csv";
                    label = "Xuất file CSV/Excel";
                }
            }
            : popup_list {
                key = "out_side";
                label = "Xuất bảng/CSV:";
                list = "Xuất cả hai bên\nChỉ bên Trái\nChỉ bên Phải";
                edit_width = 24;
            }
            : toggle {
                key = "list_empty";
                label = "Liệt kê cả cọc không có lớp (bảng + CSV)";
            }
        }
    }

    spacer;

    : boxed_radio_row {
        label = "3. Phương thức chọn vùng phân lớp";
        : radio_button {
            key = "sel_pline";
            label = "Chọn Polyline kín (hỗ trợ nhiều vùng)";
        }
        : radio_button {
            key = "sel_pick";
            label = "Pick điểm bên trong vùng (Boundary)";
        }
        : radio_button {
            key = "sel_hatch";
            label = "Chọn Hatch có sẵn (nhanh, khuyên dùng cho MCN)";
        }
    }

    spacer;

    : row {
        fixed_width = true;
        alignment = centered;
        : button {
            key = "accept";
            label = "  THỰC HIỆN (OK)  ";
            is_default = true;
            width = 20;
        }
        : button {
            key = "reset_def";
            label = "Mặc định";
            width = 14;
        }
        : button {
            key = "cancel";
            label = "Hủy bỏ";
            is_cancel = true;
            width = 14;
        }
    }
}

// ============================================================================
// Hộp thoại Vét hữu cơ (lệnh PLHUUCO)
// ============================================================================
huuco_dlg : dialog {
    label = "PHẠM VI THEO MẶT CẮT";
    : boxed_column {
        label = "Tùy chọn";
        : toggle { key = "hc_all"; label = "Liệt kê cả cọc không có hatch"; }
        : toggle { key = "hc_table"; label = "Chèn bảng thống kê CAD"; }
        : toggle { key = "hc_csv"; label = "Xuất file CSV/Excel"; }
        : edit_box { key = "prec"; label = "Số chữ số thập phân:"; edit_width = 6; }
        : edit_box { key = "txt_h"; label = "Chiều cao chữ bảng:"; edit_width = 8; }
    }
    : boxed_column {
        label = "Quy tắc nhận hatch";
        : toggle { key = "r_pat_on"; label = "Theo kiểu hatch"; }
        : toggle { key = "r_col_on"; label = "Theo màu"; }
        : toggle { key = "r_lay_on"; label = "Theo layer"; }
        : text { key = "rule_txt"; width = 46; }
        : button { key = "pick_sample"; label = "Chọn hatch mẫu..."; width = 22; }
    }
    spacer;
    : row {
        fixed_width = true;
        alignment = centered;
        : button { key = "accept"; label = "  TIẾP TỤC (OK)  "; is_default = true; width = 18; }
        : button { key = "cancel"; label = "Hủy bỏ"; is_cancel = true; width = 12; }
    }
}

// ============================================================================
// Hộp thoại Số liệu mương (lệnh PLMUONG)
// ============================================================================
muong_dlg : dialog {
    label = "SỐ LIỆU MẶT CẮT MƯƠNG";
    : boxed_column {
        label = "Tùy chọn";
        : toggle { key = "mg_table"; label = "Chèn bảng thống kê CAD"; }
        : toggle { key = "mg_csv"; label = "Xuất file CSV/Excel"; }
        : edit_box { key = "prec"; label = "Số chữ số thập phân:"; edit_width = 6; }
        : edit_box { key = "txt_h"; label = "Chiều cao chữ bảng:"; edit_width = 8; }
    }
    : boxed_column {
        label = "Kết cấu (đào = đáy mương - kết cấu)";
        : edit_box { key = "mg_hday"; label = "Hạ đáy đào dưới đáy mương (m):"; edit_width = 8; }
        : edit_box { key = "mg_mrong"; label = "Mở rộng đáy đào mỗi bên (m):"; edit_width = 8; }
        : edit_box { key = "mg_tmai"; label = "Dày lớp mái, vuông góc (m):"; edit_width = 8; }
    }
    spacer;
    : row {
        fixed_width = true;
        alignment = centered;
        : button { key = "accept"; label = "  TIẾP TỤC (OK)  "; is_default = true; width = 18; }
        : button { key = "cancel"; label = "Hủy bỏ"; is_cancel = true; width = 12; }
    }
}
