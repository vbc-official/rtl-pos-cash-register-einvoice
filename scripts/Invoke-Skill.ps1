<#
.SYNOPSIS
PowerShell runner for standalone skill repository rtl-pos-cash-register-einvoice.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/rtl-pos-cash-register-einvoice'
)

$ErrorActionPreference = 'Stop'
$SkillId = '210'
$SkillSlug = 'rtl-pos-cash-register-einvoice'
$RepoUrl = 'https://github.com/vbc-official/rtl-pos-cash-register-einvoice.git'

$RequiredInputs = @(
    @{ Field = 'Thông tin pháp nhân & Ngành nghề'; Detail = 'Mã số thuế, loại hình doanh nghiệp hoặc hộ kinh doanh, mức doanh thu và nhóm ngành nghề bán lẻ/F&B.' },
    @{ Field = 'Phần mềm POS & Nhà cung cấp HĐĐT'; Detail = 'Phần mềm tính tiền đang dùng và đơn vị cung cấp giải pháp hóa đơn điện tử (T-VAN) có kết nối trực tiếp API.' },
    @{ Field = 'Chữ ký số & Thiết bị'; Detail = 'Chữ ký số (nếu cần cho tờ khai/thủ tục đăng ký), máy tính tiền, máy in bill nhiệt K80 hiển thị mã QR tra cứu.' },
    @{ Field = 'Danh mục hàng hóa & Thuế suất'; Detail = 'Danh mục SKU kèm mã thuế suất GTGT chính xác (0%, 5%, 8% hoặc 10%, không chịu thuế) cho từng mặt hàng.' }
)
$Checklist = @(
    'Checklist điều kiện kỹ thuật và thủ tục đăng ký Mẫu 01/ĐKTĐ-HĐĐT với cơ quan thuế.',
    'Hướng dẫn vận hành xuất hóa đơn nhanh cho thu ngân tại quầy POS (khách lẻ và khách lấy MST).',
    'Quy trình xử lý đổi trả hàng, hủy/điều chỉnh hóa đơn sai sót trên máy tính tiền.',
    'Bảng đối chiếu doanh thu POS - Hóa đơn điện tử - Tiền thu thực tế cuối ngày.'
)

$WorkflowSteps = @(
    @{ Step = 'Kiểm tra điều kiện và đăng ký sử dụng với Cơ quan Thuế'; Actions = @('Rà soát đối tượng áp dụng theo Nghị định 70/2025/NĐ-CP và chuẩn bị phần mềm POS đáp ứng chuẩn kết nối chuyển dữ liệu điện tử.', 'Lập và nộp Tờ khai đăng ký/thay đổi thông tin sử dụng hóa đơn điện tử (Mẫu 01/ĐKTĐ-HĐĐT), tích chọn hình thức ''Hóa đơn điện tử có mã khởi tạo từ máy tính tiền''.') },
    @{ Step = 'Cấu hình dải ký hiệu, thuế suất và kết nối POS - HĐĐT'; Actions = @('Thiết lập dải ký hiệu hóa đơn riêng cho máy tính tiền (có ký tự ''M'' theo chuẩn quy định) phân tách với hóa đơn điện tử thông thường (nếu dùng song song).', 'Kiểm tra gán đúng thuế suất GTGT cho từng SKU trên POS và cấu hình mẫu bill K80 có in mã tra cứu/QR code hóa đơn.') },
    @{ Step = 'Vận hành xuất hóa đơn tức thời tại quầy thu ngân'; Actions = @('Khi khách thanh toán xong trên POS, hệ thống tự động sinh hóa đơn máy tính tiền (không bắt buộc có chữ ký số của người bán trên từng hóa đơn lẻ).', 'Nếu khách lẻ không cung cấp thông tin: xuất theo thông tin khách lẻ; nếu khách doanh nghiệp yêu cầu lấy hóa đơn: nhập MST, tên công ty, email nhận hóa đơn ngay tại quầy.') },
    @{ Step = 'Chuyển dữ liệu đến Cơ quan Thuế và đối chiếu cuối ngày'; Actions = @('Cấu hình hệ thống tự động gửi toàn bộ dữ liệu hóa đơn điện tử khởi tạo từ máy tính tiền về cơ quan thuế trong ngày (hoặc theo phiên kết nối quy định).', 'Cuối ca/cuối ngày, đối chiếu tổng doanh thu trên báo cáo bán hàng POS với tổng số tiền đã phát hành trên hệ thống hóa đơn điện tử.') },
    @{ Step = 'Xử lý sai sót, khách đổi trả hàng tại quầy'; Actions = @('Trường hợp khách trả lại hàng hoặc phát hiện sai sót số lượng/đơn giá/thuế suất: lập hóa đơn điều chỉnh hoặc thay thế theo đúng quy định của NĐ 70/2025/NĐ-CP và ghi rõ lý do.', 'Gửi thông báo sai sót (Mẫu 04/SS-HĐĐT nếu thuộc trường hợp phải thông báo) và lưu trữ chứng từ hoàn trả kèm hóa đơn điều chỉnh.') }
)
$Rules = @(
    'Nguyên tắc lập hóa đơn bán lẻ: Thời điểm lập hóa đơn là thời điểm chuyển giao quyền sở hữu/sử dụng hàng hóa hoặc hoàn thành cung cấp dịch vụ, không phân biệt đã thu tiền hay chưa.',
    'Đặc điểm HĐĐT từ máy tính tiền: Có ký hiệu riêng nhận diện (chữ M), không bắt buộc có chữ ký số trên từng hóa đơn, khoản chi mua hàng hóa sử dụng hóa đơn này vẫn được tính vào chi phí được trừ nếu hợp lệ.',
    'Quy tắc khớp doanh thu: Doanh thu ghi nhận trên sổ kế toán/báo cáo thuế = Tổng tiền trước thuế trên HĐĐT từ máy tính tiền + HĐĐT thông thường (nếu có) - Giá trị hóa đơn điều chỉnh giảm/trả hàng.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Vận hành Hóa đơn điện tử khởi tạo từ máy tính tiền POS theo NĐ 70/2025'
            Category = 'Bán lẻ, POS, Kho vận & Chuỗi cung ứng'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
