#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="255"
SKILL_SLUG="xnk-commercial-invoice-packing-list"
REPO_URL="https://github.com/vbc-official/xnk-commercial-invoice-packing-list.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Thông tin Seller & Buyer" "Tên, địa chỉ, số điện thoại/email, mã số thuế (nếu cần), và thông tin Consignee/Notify Party nếu khác Buyer."
  printf '  - %s: %s\n' "Chi tiết từng mặt hàng" "Tên hàng tiếng Anh, mã hàng (SKU), mã HS (nếu ghi), số lượng, đơn vị tính, đơn giá, thành tiền."
  printf '  - %s: %s\n' "Thông số đóng gói thực tế" "Loại kiện (Carton, Pallet, Crate, Drum), số kiện, Trọng lượng tịnh (Net Weight), Trọng lượng cả bì (Gross Weight), Thể tích (CBM)."
  printf '  - %s: %s\n' "Điều kiện giao hàng & thanh toán" "Số Hợp đồng/PO, số L/C, Incoterms 2020, cảng đi/cảng đến, xuất xứ hàng hóa (Country of Origin)."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Mẫu Commercial Invoice chuẩn quốc tế đã điền đầy đủ thông tin và công thức tự kiểm tra."
  printf '%s\n' "2. [ ] Mẫu Packing List chi tiết theo từng kiện/pallet."
  printf '%s\n' "3. [ ] Bảng đối soát khớp số liệu giữa Invoice - Packing List - B/L."
  printf '%s\n' "4. [ ] Lưu ý xử lý riêng đối với hàng mẫu/hàng FOC hoặc hàng giảm giá."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
