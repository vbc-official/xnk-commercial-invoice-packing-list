# Lập Commercial Invoice và Packing List chuẩn xuất nhập khẩu

> **Nhóm chuyên môn:** Xuất Nhập Khẩu, Hải quan & Logistics | **Kho độc lập:** `vbc-official/xnk-commercial-invoice-packing-list` | **Giấy phép:** MIT

Hướng dẫn lập Hóa đơn thương mại (Commercial Invoice) và Phiếu đóng gói (Packing List) chính xác tuyệt đối về quy cách, trọng lượng, số kiện, trị giá và thông tin đối soát hải quan, ngân hàng.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Lập Commercial Invoice và Packing List chuẩn xuất nhập khẩu** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Khi chuẩn bị bộ chứng từ xuất khẩu gửi khách hàng, khai báo hải quan và nộp ngân hàng.
- Khi nhận Invoice và Packing List từ nhà cung cấp nước ngoài để kiểm tra trước khi làm thủ tục nhập khẩu.
- Khi cần tách hoặc gộp dòng hàng trên Invoice/Packing List để khớp tờ khai VNACCS và chứng nhận xuất xứ C/O.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `xnk-commercial-invoice-packing-list` để thực hiện: Lập Commercial Invoice và Packing List chuẩn xuất nhập khẩu."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Lập Commercial Invoice và Packing List chuẩn xuất nhập khẩu."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Lập Commercial Invoice và Packing List chuẩn xuất nhập khẩu."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Luật Hải quan 2014 và Thông tư 38/2015/TT-BTC (sửa đổi bởi Thông tư 39/2018/TT-BTC) quy định chứng từ thuộc hồ sơ hải quan.
- Chuẩn mực lập chứng từ thương mại quốc tế theo ISBP 821 (Mục C - Invoices, Mục M - Packing List).
- Quy định kiểm dịch thực vật/đóng gói gỗ ISPM 15 (nếu dùng pallet gỗ).

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Thông tin Seller & Buyer** | Tên, địa chỉ, số điện thoại/email, mã số thuế (nếu cần), và thông tin Consignee/Notify Party nếu khác Buyer. |
| **Chi tiết từng mặt hàng** | Tên hàng tiếng Anh, mã hàng (SKU), mã HS (nếu ghi), số lượng, đơn vị tính, đơn giá, thành tiền. |
| **Thông số đóng gói thực tế** | Loại kiện (Carton, Pallet, Crate, Drum), số kiện, Trọng lượng tịnh (Net Weight), Trọng lượng cả bì (Gross Weight), Thể tích (CBM). |
| **Điều kiện giao hàng & thanh toán** | Số Hợp đồng/PO, số L/C, Incoterms 2020, cảng đi/cảng đến, xuất xứ hàng hóa (Country of Origin). |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Thông tin Seller & Buyer": "<Tên, địa chỉ, số điện thoại/email, mã số thuế (n>",
  "Chi tiết từng mặt hàng": "<Tên hàng tiếng Anh, mã hàng (SKU), mã HS (nếu gh>",
  "Thông số đóng gói thực tế": "<Loại kiện (Carton, Pallet, Crate, Drum), số kiện>",
  "Điều kiện giao hàng & thanh toán": "<Số Hợp đồng/PO, số L/C, Incoterms 2020, cảng đi/>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Thiết lập phần tiêu đề và thông tin định danh chứng từ
  - Đặt tên rõ ràng là 'COMMERCIAL INVOICE' (không dùng Proforma Invoice cho thông quan chính thức) và 'PACKING LIST'.
  - Cấp số chứng từ duy nhất, ngày phát hành hợp lý và tham chiếu đúng số Hợp đồng / số L/C.

### Bước 2: Chuẩn hóa bảng kê hàng hóa và trị giá trên Commercial Invoice
  - Kiểm tra phép nhân Đơn giá x Số lượng = Thành tiền cho từng dòng, tổng cộng (Total Amount) bằng số và bằng chữ.
  - Tách riêng các khoản chi phí cộng thêm hoặc giảm trừ (ví dụ: Freight, Insurance, Discount, Packing Charge) nếu hợp đồng quy định, đảm bảo khớp điều kiện Incoterms.

### Bước 3: Xây dựng bảng kê đóng gói chi tiết trên Packing List
  - Thể hiện rõ số lượng kiện hàng, quy cách đóng gói (ví dụ: 100 Cartons on 5 Pallets), kích thước kiện (L x W x H).
  - Đảm bảo Net Weight (NW) < Gross Weight (GW) ở từng dòng và tổng NW, tổng GW, tổng CBM khớp với cân thực tế tại kho.

### Bước 4: Đối chiếu chéo đồng bộ 3 chứng từ cốt lõi
  - Khớp 100% số kiện, tổng Gross Weight và tổng CBM giữa Packing List với Vận đơn (B/L hoặc AWB).
  - Khớp mô tả hàng hóa, số lượng và trị giá giữa Commercial Invoice với Tờ khai hải quan và C/O.

### Bước 5: Kiểm tra ký tên, đóng dấu và xuất bản
  - Kiểm tra yêu cầu ký tay/đóng dấu (nếu khai hải quan hoặc L/C đòi hỏi bản gốc có chữ ký) và ghi rõ Country of Origin.
  - Lưu bản PDF và file gốc có dấu ngày phát hành để đồng bộ dữ liệu khi truyền tờ khai VNACCS và xin C/O.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Luôn đảm bảo: Net Weight (NW) < Gross Weight (GW) (trừ hàng lỏng/khí không bao bì, nhưng vẫn phải logic).
- Tổng CBM = Tổng (Dài x Rộng x Cao theo mét x Số kiện cùng kích thước).
- Trong giao dịch L/C, Commercial Invoice bắt buộc phải do người thụ hưởng (Beneficiary) phát hành và đứng tên người mở L/C (Applicant).

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Dùng Proforma Invoice đi khai hải quan hoặc nộp ngân hàng thanh toán L/C.
- [!] Tổng Gross Weight hoặc Số kiện trên Packing List lệch với B/L dẫn đến hải quan bắt giải trình/sửa vận đơn.
- [!] Ghi giá trên Invoice bằng 0 cho hàng mẫu/hàng tặng kèm (FOC - Free of Charge) mà không ghi chú 'Value for customs purpose only', gây vướng mắc khi tính thuế hải quan.

### Checklist đầu ra bắt buộc
- [ ] Mẫu Commercial Invoice chuẩn quốc tế đã điền đầy đủ thông tin và công thức tự kiểm tra.
- [ ] Mẫu Packing List chi tiết theo từng kiện/pallet.
- [ ] Bảng đối soát khớp số liệu giữa Invoice - Packing List - B/L.
- [ ] Lưu ý xử lý riêng đối với hàng mẫu/hàng FOC hoặc hàng giảm giá.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/xnk-commercial-invoice-packing-list.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\xnk-commercial-invoice-packing-list` (Windows) hoặc `~/.gemini/config/plugins/xnk-commercial-invoice-packing-list` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/xnk-commercial-invoice-packing-list/` vào `.agents/skills/xnk-commercial-invoice-packing-list` hoặc `.claude/skills/xnk-commercial-invoice-packing-list`.

### Cấu trúc tệp trong Repository
```text
xnk-commercial-invoice-packing-list/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/xnk-commercial-invoice-packing-list/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
