#!/usr/bin/env python3
"""Python runner and input validator for rtl-pos-cash-register-einvoice."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "210",
  "slug": "rtl-pos-cash-register-einvoice",
  "title": "Vận hành Hóa đơn điện tử khởi tạo từ máy tính tiền POS theo NĐ 70/2025",
  "description": "Hướng dẫn thiết lập, đăng ký và vận hành xuất Hóa đơn điện tử khởi tạo từ máy tính tiền có kết nối chuyển dữ liệu với cơ quan thuế cho cửa hàng bán lẻ, F&B theo quy định của Nghị định 70/2025/NĐ-CP.",
  "category": "Bán lẻ, POS, Kho vận & Chuỗi cung ứng",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Thông tin pháp nhân & Ngành nghề",
      "detail": "Mã số thuế, loại hình doanh nghiệp hoặc hộ kinh doanh, mức doanh thu và nhóm ngành nghề bán lẻ/F&B."
    },
    {
      "field": "Phần mềm POS & Nhà cung cấp HĐĐT",
      "detail": "Phần mềm tính tiền đang dùng và đơn vị cung cấp giải pháp hóa đơn điện tử (T-VAN) có kết nối trực tiếp API."
    },
    {
      "field": "Chữ ký số & Thiết bị",
      "detail": "Chữ ký số (nếu cần cho tờ khai/thủ tục đăng ký), máy tính tiền, máy in bill nhiệt K80 hiển thị mã QR tra cứu."
    },
    {
      "field": "Danh mục hàng hóa & Thuế suất",
      "detail": "Danh mục SKU kèm mã thuế suất GTGT chính xác (0%, 5%, 8% hoặc 10%, không chịu thuế) cho từng mặt hàng."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Kiểm tra điều kiện và đăng ký sử dụng với Cơ quan Thuế",
      "actions": [
        "Rà soát đối tượng áp dụng theo Nghị định 70/2025/NĐ-CP và chuẩn bị phần mềm POS đáp ứng chuẩn kết nối chuyển dữ liệu điện tử.",
        "Lập và nộp Tờ khai đăng ký/thay đổi thông tin sử dụng hóa đơn điện tử (Mẫu 01/ĐKTĐ-HĐĐT), tích chọn hình thức 'Hóa đơn điện tử có mã khởi tạo từ máy tính tiền'."
      ]
    },
    {
      "stepTitle": "Cấu hình dải ký hiệu, thuế suất và kết nối POS - HĐĐT",
      "actions": [
        "Thiết lập dải ký hiệu hóa đơn riêng cho máy tính tiền (có ký tự 'M' theo chuẩn quy định) phân tách với hóa đơn điện tử thông thường (nếu dùng song song).",
        "Kiểm tra gán đúng thuế suất GTGT cho từng SKU trên POS và cấu hình mẫu bill K80 có in mã tra cứu/QR code hóa đơn."
      ]
    },
    {
      "stepTitle": "Vận hành xuất hóa đơn tức thời tại quầy thu ngân",
      "actions": [
        "Khi khách thanh toán xong trên POS, hệ thống tự động sinh hóa đơn máy tính tiền (không bắt buộc có chữ ký số của người bán trên từng hóa đơn lẻ).",
        "Nếu khách lẻ không cung cấp thông tin: xuất theo thông tin khách lẻ; nếu khách doanh nghiệp yêu cầu lấy hóa đơn: nhập MST, tên công ty, email nhận hóa đơn ngay tại quầy."
      ]
    },
    {
      "stepTitle": "Chuyển dữ liệu đến Cơ quan Thuế và đối chiếu cuối ngày",
      "actions": [
        "Cấu hình hệ thống tự động gửi toàn bộ dữ liệu hóa đơn điện tử khởi tạo từ máy tính tiền về cơ quan thuế trong ngày (hoặc theo phiên kết nối quy định).",
        "Cuối ca/cuối ngày, đối chiếu tổng doanh thu trên báo cáo bán hàng POS với tổng số tiền đã phát hành trên hệ thống hóa đơn điện tử."
      ]
    },
    {
      "stepTitle": "Xử lý sai sót, khách đổi trả hàng tại quầy",
      "actions": [
        "Trường hợp khách trả lại hàng hoặc phát hiện sai sót số lượng/đơn giá/thuế suất: lập hóa đơn điều chỉnh hoặc thay thế theo đúng quy định của NĐ 70/2025/NĐ-CP và ghi rõ lý do.",
        "Gửi thông báo sai sót (Mẫu 04/SS-HĐĐT nếu thuộc trường hợp phải thông báo) và lưu trữ chứng từ hoàn trả kèm hóa đơn điều chỉnh."
      ]
    }
  ],
  "rules": [
    "Nguyên tắc lập hóa đơn bán lẻ: Thời điểm lập hóa đơn là thời điểm chuyển giao quyền sở hữu/sử dụng hàng hóa hoặc hoàn thành cung cấp dịch vụ, không phân biệt đã thu tiền hay chưa.",
    "Đặc điểm HĐĐT từ máy tính tiền: Có ký hiệu riêng nhận diện (chữ M), không bắt buộc có chữ ký số trên từng hóa đơn, khoản chi mua hàng hóa sử dụng hóa đơn này vẫn được tính vào chi phí được trừ nếu hợp lệ.",
    "Quy tắc khớp doanh thu: Doanh thu ghi nhận trên sổ kế toán/báo cáo thuế = Tổng tiền trước thuế trên HĐĐT từ máy tính tiền + HĐĐT thông thường (nếu có) - Giá trị hóa đơn điều chỉnh giảm/trả hàng."
  ],
  "pitfalls": [
    "Gom doanh thu bán lẻ nhiều ngày mới xuất 1 hóa đơn tổng hoặc không xuất hóa đơn cho khách lẻ không lấy bill dẫn đến rủi ro phạt trốn thuế/xuất hóa đơn sai thời điểm.",
    "Áp sai thuế suất GTGT (ví dụ hàng 10% nhưng cấu hình nhầm 8% trên POS) khi chính sách giảm thuế thay đổi.",
    "Mất kết nối internet tại cửa hàng khiến dữ liệu hóa đơn máy tính tiền không được truyền về cơ quan thuế trong ngày mà nhân viên không hay biết."
  ],
  "checklist": [
    "Checklist điều kiện kỹ thuật và thủ tục đăng ký Mẫu 01/ĐKTĐ-HĐĐT với cơ quan thuế.",
    "Hướng dẫn vận hành xuất hóa đơn nhanh cho thu ngân tại quầy POS (khách lẻ và khách lấy MST).",
    "Quy trình xử lý đổi trả hàng, hủy/điều chỉnh hóa đơn sai sót trên máy tính tiền.",
    "Bảng đối chiếu doanh thu POS - Hóa đơn điện tử - Tiền thu thực tế cuối ngày."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
