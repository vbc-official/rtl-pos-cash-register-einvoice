#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="210"
SKILL_SLUG="rtl-pos-cash-register-einvoice"
REPO_URL="https://github.com/vbc-official/rtl-pos-cash-register-einvoice.git"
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
  printf '  - %s: %s\n' "Thông tin pháp nhân & Ngành nghề" "Mã số thuế, loại hình doanh nghiệp hoặc hộ kinh doanh, mức doanh thu và nhóm ngành nghề bán lẻ/F&B."
  printf '  - %s: %s\n' "Phần mềm POS & Nhà cung cấp HĐĐT" "Phần mềm tính tiền đang dùng và đơn vị cung cấp giải pháp hóa đơn điện tử (T-VAN) có kết nối trực tiếp API."
  printf '  - %s: %s\n' "Chữ ký số & Thiết bị" "Chữ ký số (nếu cần cho tờ khai/thủ tục đăng ký), máy tính tiền, máy in bill nhiệt K80 hiển thị mã QR tra cứu."
  printf '  - %s: %s\n' "Danh mục hàng hóa & Thuế suất" "Danh mục SKU kèm mã thuế suất GTGT chính xác (0%, 5%, 8% hoặc 10%, không chịu thuế) cho từng mặt hàng."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Checklist điều kiện kỹ thuật và thủ tục đăng ký Mẫu 01/ĐKTĐ-HĐĐT với cơ quan thuế."
  printf '%s\n' "2. [ ] Hướng dẫn vận hành xuất hóa đơn nhanh cho thu ngân tại quầy POS (khách lẻ và khách lấy MST)."
  printf '%s\n' "3. [ ] Quy trình xử lý đổi trả hàng, hủy/điều chỉnh hóa đơn sai sót trên máy tính tiền."
  printf '%s\n' "4. [ ] Bảng đối chiếu doanh thu POS - Hóa đơn điện tử - Tiền thu thực tế cuối ngày."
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
