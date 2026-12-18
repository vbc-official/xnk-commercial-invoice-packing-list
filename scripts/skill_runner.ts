import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
