# Vận hành Hóa đơn điện tử khởi tạo từ máy tính tiền POS theo NĐ 70/2025

> **Nhóm chuyên môn:** Bán lẻ, POS, Kho vận & Chuỗi cung ứng | **Kho độc lập:** `vbc-official/rtl-pos-cash-register-einvoice` | **Giấy phép:** MIT

Hướng dẫn thiết lập, đăng ký và vận hành xuất Hóa đơn điện tử khởi tạo từ máy tính tiền có kết nối chuyển dữ liệu với cơ quan thuế cho cửa hàng bán lẻ, F&B theo quy định của Nghị định 70/2025/NĐ-CP.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Vận hành Hóa đơn điện tử khởi tạo từ máy tính tiền POS theo NĐ 70/2025** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Cửa hàng bán lẻ, siêu thị mini, nhà hàng, quán ăn, trung tâm thương mại thuộc đối tượng bắt buộc hoặc đăng ký sử dụng hóa đơn điện tử khởi tạo từ máy tính tiền.
- Cần chuyển đổi quy trình từ xuất hóa đơn cuối ngày sang xuất hóa đơn điện tử tức thời ngay tại quầy POS theo quy định mới nhất năm 2025-2026.
- Cần xử lý các tình huống sai sót, trả hàng hoàn tiền, đổi hàng hoặc khách hàng lấy/không lấy thông tin thuế trên hóa đơn máy tính tiền.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `rtl-pos-cash-register-einvoice` để thực hiện: Vận hành Hóa đơn điện tử khởi tạo từ máy tính tiền POS theo NĐ 70/2025."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Vận hành Hóa đơn điện tử khởi tạo từ máy tính tiền POS theo NĐ 70/2025."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Vận hành Hóa đơn điện tử khởi tạo từ máy tính tiền POS theo NĐ 70/2025."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Nghị định 70/2025/NĐ-CP (sửa đổi, bổ sung Nghị định 123/2020/NĐ-CP) về hóa đơn, chứng từ, đặc biệt quy định mở rộng đối tượng và cách thức vận hành Hóa đơn điện tử khởi tạo từ máy tính tiền.
- Luật Quản lý thuế số 38/2019/QH14 và Luật Thuế giá trị gia tăng hiện hành.
- Thông tư hướng dẫn của Bộ Tài chính về chuẩn dữ liệu, ký hiệu hóa đơn máy tính tiền (ký hiệu chữ M) và truyền nhận dữ liệu với Tổng cục Thuế.

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Thông tin pháp nhân & Ngành nghề** | Mã số thuế, loại hình doanh nghiệp hoặc hộ kinh doanh, mức doanh thu và nhóm ngành nghề bán lẻ/F&B. |
| **Phần mềm POS & Nhà cung cấp HĐĐT** | Phần mềm tính tiền đang dùng và đơn vị cung cấp giải pháp hóa đơn điện tử (T-VAN) có kết nối trực tiếp API. |
| **Chữ ký số & Thiết bị** | Chữ ký số (nếu cần cho tờ khai/thủ tục đăng ký), máy tính tiền, máy in bill nhiệt K80 hiển thị mã QR tra cứu. |
| **Danh mục hàng hóa & Thuế suất** | Danh mục SKU kèm mã thuế suất GTGT chính xác (0%, 5%, 8% hoặc 10%, không chịu thuế) cho từng mặt hàng. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Thông tin pháp nhân & Ngành nghề": "<Mã số thuế, loại hình doanh nghiệp hoặc hộ kinh >",
  "Phần mềm POS & Nhà cung cấp HĐĐT": "<Phần mềm tính tiền đang dùng và đơn vị cung cấp >",
  "Chữ ký số & Thiết bị": "<Chữ ký số (nếu cần cho tờ khai/thủ tục đăng ký),>",
  "Danh mục hàng hóa & Thuế suất": "<Danh mục SKU kèm mã thuế suất GTGT chính xác (0%>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Kiểm tra điều kiện và đăng ký sử dụng với Cơ quan Thuế
  - Rà soát đối tượng áp dụng theo Nghị định 70/2025/NĐ-CP và chuẩn bị phần mềm POS đáp ứng chuẩn kết nối chuyển dữ liệu điện tử.
  - Lập và nộp Tờ khai đăng ký/thay đổi thông tin sử dụng hóa đơn điện tử (Mẫu 01/ĐKTĐ-HĐĐT), tích chọn hình thức 'Hóa đơn điện tử có mã khởi tạo từ máy tính tiền'.

### Bước 2: Cấu hình dải ký hiệu, thuế suất và kết nối POS - HĐĐT
  - Thiết lập dải ký hiệu hóa đơn riêng cho máy tính tiền (có ký tự 'M' theo chuẩn quy định) phân tách với hóa đơn điện tử thông thường (nếu dùng song song).
  - Kiểm tra gán đúng thuế suất GTGT cho từng SKU trên POS và cấu hình mẫu bill K80 có in mã tra cứu/QR code hóa đơn.

### Bước 3: Vận hành xuất hóa đơn tức thời tại quầy thu ngân
  - Khi khách thanh toán xong trên POS, hệ thống tự động sinh hóa đơn máy tính tiền (không bắt buộc có chữ ký số của người bán trên từng hóa đơn lẻ).
  - Nếu khách lẻ không cung cấp thông tin: xuất theo thông tin khách lẻ; nếu khách doanh nghiệp yêu cầu lấy hóa đơn: nhập MST, tên công ty, email nhận hóa đơn ngay tại quầy.

### Bước 4: Chuyển dữ liệu đến Cơ quan Thuế và đối chiếu cuối ngày
  - Cấu hình hệ thống tự động gửi toàn bộ dữ liệu hóa đơn điện tử khởi tạo từ máy tính tiền về cơ quan thuế trong ngày (hoặc theo phiên kết nối quy định).
  - Cuối ca/cuối ngày, đối chiếu tổng doanh thu trên báo cáo bán hàng POS với tổng số tiền đã phát hành trên hệ thống hóa đơn điện tử.

### Bước 5: Xử lý sai sót, khách đổi trả hàng tại quầy
  - Trường hợp khách trả lại hàng hoặc phát hiện sai sót số lượng/đơn giá/thuế suất: lập hóa đơn điều chỉnh hoặc thay thế theo đúng quy định của NĐ 70/2025/NĐ-CP và ghi rõ lý do.
  - Gửi thông báo sai sót (Mẫu 04/SS-HĐĐT nếu thuộc trường hợp phải thông báo) và lưu trữ chứng từ hoàn trả kèm hóa đơn điều chỉnh.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Nguyên tắc lập hóa đơn bán lẻ: Thời điểm lập hóa đơn là thời điểm chuyển giao quyền sở hữu/sử dụng hàng hóa hoặc hoàn thành cung cấp dịch vụ, không phân biệt đã thu tiền hay chưa.
- Đặc điểm HĐĐT từ máy tính tiền: Có ký hiệu riêng nhận diện (chữ M), không bắt buộc có chữ ký số trên từng hóa đơn, khoản chi mua hàng hóa sử dụng hóa đơn này vẫn được tính vào chi phí được trừ nếu hợp lệ.
- Quy tắc khớp doanh thu: Doanh thu ghi nhận trên sổ kế toán/báo cáo thuế = Tổng tiền trước thuế trên HĐĐT từ máy tính tiền + HĐĐT thông thường (nếu có) - Giá trị hóa đơn điều chỉnh giảm/trả hàng.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Gom doanh thu bán lẻ nhiều ngày mới xuất 1 hóa đơn tổng hoặc không xuất hóa đơn cho khách lẻ không lấy bill dẫn đến rủi ro phạt trốn thuế/xuất hóa đơn sai thời điểm.
- [!] Áp sai thuế suất GTGT (ví dụ hàng 10% nhưng cấu hình nhầm 8% trên POS) khi chính sách giảm thuế thay đổi.
- [!] Mất kết nối internet tại cửa hàng khiến dữ liệu hóa đơn máy tính tiền không được truyền về cơ quan thuế trong ngày mà nhân viên không hay biết.

### Checklist đầu ra bắt buộc
- [ ] Checklist điều kiện kỹ thuật và thủ tục đăng ký Mẫu 01/ĐKTĐ-HĐĐT với cơ quan thuế.
- [ ] Hướng dẫn vận hành xuất hóa đơn nhanh cho thu ngân tại quầy POS (khách lẻ và khách lấy MST).
- [ ] Quy trình xử lý đổi trả hàng, hủy/điều chỉnh hóa đơn sai sót trên máy tính tiền.
- [ ] Bảng đối chiếu doanh thu POS - Hóa đơn điện tử - Tiền thu thực tế cuối ngày.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/rtl-pos-cash-register-einvoice.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\rtl-pos-cash-register-einvoice` (Windows) hoặc `~/.gemini/config/plugins/rtl-pos-cash-register-einvoice` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/rtl-pos-cash-register-einvoice/` vào `.agents/skills/rtl-pos-cash-register-einvoice` hoặc `.claude/skills/rtl-pos-cash-register-einvoice`.

### Cấu trúc tệp trong Repository
```text
rtl-pos-cash-register-einvoice/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/rtl-pos-cash-register-einvoice/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
