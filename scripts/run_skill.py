#!/usr/bin/env python3
"""Python runner and input validator for xnk-commercial-invoice-packing-list."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "255",
  "slug": "xnk-commercial-invoice-packing-list",
  "title": "Lập Commercial Invoice và Packing List chuẩn xuất nhập khẩu",
  "description": "Hướng dẫn lập Hóa đơn thương mại (Commercial Invoice) và Phiếu đóng gói (Packing List) chính xác tuyệt đối về quy cách, trọng lượng, số kiện, trị giá và thông tin đối soát hải quan, ngân hàng.",
  "category": "Xuất Nhập Khẩu, Hải quan & Logistics",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Thông tin Seller & Buyer",
      "detail": "Tên, địa chỉ, số điện thoại/email, mã số thuế (nếu cần), và thông tin Consignee/Notify Party nếu khác Buyer."
    },
    {
      "field": "Chi tiết từng mặt hàng",
      "detail": "Tên hàng tiếng Anh, mã hàng (SKU), mã HS (nếu ghi), số lượng, đơn vị tính, đơn giá, thành tiền."
    },
    {
      "field": "Thông số đóng gói thực tế",
      "detail": "Loại kiện (Carton, Pallet, Crate, Drum), số kiện, Trọng lượng tịnh (Net Weight), Trọng lượng cả bì (Gross Weight), Thể tích (CBM)."
    },
    {
      "field": "Điều kiện giao hàng & thanh toán",
      "detail": "Số Hợp đồng/PO, số L/C, Incoterms 2020, cảng đi/cảng đến, xuất xứ hàng hóa (Country of Origin)."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Thiết lập phần tiêu đề và thông tin định danh chứng từ",
      "actions": [
        "Đặt tên rõ ràng là 'COMMERCIAL INVOICE' (không dùng Proforma Invoice cho thông quan chính thức) và 'PACKING LIST'.",
        "Cấp số chứng từ duy nhất, ngày phát hành hợp lý và tham chiếu đúng số Hợp đồng / số L/C."
      ]
    },
    {
      "stepTitle": "Chuẩn hóa bảng kê hàng hóa và trị giá trên Commercial Invoice",
      "actions": [
        "Kiểm tra phép nhân Đơn giá x Số lượng = Thành tiền cho từng dòng, tổng cộng (Total Amount) bằng số và bằng chữ.",
        "Tách riêng các khoản chi phí cộng thêm hoặc giảm trừ (ví dụ: Freight, Insurance, Discount, Packing Charge) nếu hợp đồng quy định, đảm bảo khớp điều kiện Incoterms."
      ]
    },
    {
      "stepTitle": "Xây dựng bảng kê đóng gói chi tiết trên Packing List",
      "actions": [
        "Thể hiện rõ số lượng kiện hàng, quy cách đóng gói (ví dụ: 100 Cartons on 5 Pallets), kích thước kiện (L x W x H).",
        "Đảm bảo Net Weight (NW) < Gross Weight (GW) ở từng dòng và tổng NW, tổng GW, tổng CBM khớp với cân thực tế tại kho."
      ]
    },
    {
      "stepTitle": "Đối chiếu chéo đồng bộ 3 chứng từ cốt lõi",
      "actions": [
        "Khớp 100% số kiện, tổng Gross Weight và tổng CBM giữa Packing List với Vận đơn (B/L hoặc AWB).",
        "Khớp mô tả hàng hóa, số lượng và trị giá giữa Commercial Invoice với Tờ khai hải quan và C/O."
      ]
    },
    {
      "stepTitle": "Kiểm tra ký tên, đóng dấu và xuất bản",
      "actions": [
        "Kiểm tra yêu cầu ký tay/đóng dấu (nếu khai hải quan hoặc L/C đòi hỏi bản gốc có chữ ký) và ghi rõ Country of Origin.",
        "Lưu bản PDF và file gốc có dấu ngày phát hành để đồng bộ dữ liệu khi truyền tờ khai VNACCS và xin C/O."
      ]
    }
  ],
  "rules": [
    "Luôn đảm bảo: Net Weight (NW) < Gross Weight (GW) (trừ hàng lỏng/khí không bao bì, nhưng vẫn phải logic).",
    "Tổng CBM = Tổng (Dài x Rộng x Cao theo mét x Số kiện cùng kích thước).",
    "Trong giao dịch L/C, Commercial Invoice bắt buộc phải do người thụ hưởng (Beneficiary) phát hành và đứng tên người mở L/C (Applicant)."
  ],
  "pitfalls": [
    "Dùng Proforma Invoice đi khai hải quan hoặc nộp ngân hàng thanh toán L/C.",
    "Tổng Gross Weight hoặc Số kiện trên Packing List lệch với B/L dẫn đến hải quan bắt giải trình/sửa vận đơn.",
    "Ghi giá trên Invoice bằng 0 cho hàng mẫu/hàng tặng kèm (FOC - Free of Charge) mà không ghi chú 'Value for customs purpose only', gây vướng mắc khi tính thuế hải quan."
  ],
  "checklist": [
    "Mẫu Commercial Invoice chuẩn quốc tế đã điền đầy đủ thông tin và công thức tự kiểm tra.",
    "Mẫu Packing List chi tiết theo từng kiện/pallet.",
    "Bảng đối soát khớp số liệu giữa Invoice - Packing List - B/L.",
    "Lưu ý xử lý riêng đối với hàng mẫu/hàng FOC hoặc hàng giảm giá."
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
