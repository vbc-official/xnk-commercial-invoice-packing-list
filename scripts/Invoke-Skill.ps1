<#
.SYNOPSIS
PowerShell runner for standalone skill repository xnk-commercial-invoice-packing-list.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/xnk-commercial-invoice-packing-list'
)

$ErrorActionPreference = 'Stop'
$SkillId = '255'
$SkillSlug = 'xnk-commercial-invoice-packing-list'
$RepoUrl = 'https://github.com/vbc-official/xnk-commercial-invoice-packing-list.git'

$RequiredInputs = @(
    @{ Field = 'Thông tin Seller & Buyer'; Detail = 'Tên, địa chỉ, số điện thoại/email, mã số thuế (nếu cần), và thông tin Consignee/Notify Party nếu khác Buyer.' },
    @{ Field = 'Chi tiết từng mặt hàng'; Detail = 'Tên hàng tiếng Anh, mã hàng (SKU), mã HS (nếu ghi), số lượng, đơn vị tính, đơn giá, thành tiền.' },
    @{ Field = 'Thông số đóng gói thực tế'; Detail = 'Loại kiện (Carton, Pallet, Crate, Drum), số kiện, Trọng lượng tịnh (Net Weight), Trọng lượng cả bì (Gross Weight), Thể tích (CBM).' },
    @{ Field = 'Điều kiện giao hàng & thanh toán'; Detail = 'Số Hợp đồng/PO, số L/C, Incoterms 2020, cảng đi/cảng đến, xuất xứ hàng hóa (Country of Origin).' }
)
$Checklist = @(
    'Mẫu Commercial Invoice chuẩn quốc tế đã điền đầy đủ thông tin và công thức tự kiểm tra.',
    'Mẫu Packing List chi tiết theo từng kiện/pallet.',
    'Bảng đối soát khớp số liệu giữa Invoice - Packing List - B/L.',
    'Lưu ý xử lý riêng đối với hàng mẫu/hàng FOC hoặc hàng giảm giá.'
)

$WorkflowSteps = @(
    @{ Step = 'Thiết lập phần tiêu đề và thông tin định danh chứng từ'; Actions = @('Đặt tên rõ ràng là ''COMMERCIAL INVOICE'' (không dùng Proforma Invoice cho thông quan chính thức) và ''PACKING LIST''.', 'Cấp số chứng từ duy nhất, ngày phát hành hợp lý và tham chiếu đúng số Hợp đồng / số L/C.') },
    @{ Step = 'Chuẩn hóa bảng kê hàng hóa và trị giá trên Commercial Invoice'; Actions = @('Kiểm tra phép nhân Đơn giá x Số lượng = Thành tiền cho từng dòng, tổng cộng (Total Amount) bằng số và bằng chữ.', 'Tách riêng các khoản chi phí cộng thêm hoặc giảm trừ (ví dụ: Freight, Insurance, Discount, Packing Charge) nếu hợp đồng quy định, đảm bảo khớp điều kiện Incoterms.') },
    @{ Step = 'Xây dựng bảng kê đóng gói chi tiết trên Packing List'; Actions = @('Thể hiện rõ số lượng kiện hàng, quy cách đóng gói (ví dụ: 100 Cartons on 5 Pallets), kích thước kiện (L x W x H).', 'Đảm bảo Net Weight (NW) < Gross Weight (GW) ở từng dòng và tổng NW, tổng GW, tổng CBM khớp với cân thực tế tại kho.') },
    @{ Step = 'Đối chiếu chéo đồng bộ 3 chứng từ cốt lõi'; Actions = @('Khớp 100% số kiện, tổng Gross Weight và tổng CBM giữa Packing List với Vận đơn (B/L hoặc AWB).', 'Khớp mô tả hàng hóa, số lượng và trị giá giữa Commercial Invoice với Tờ khai hải quan và C/O.') },
    @{ Step = 'Kiểm tra ký tên, đóng dấu và xuất bản'; Actions = @('Kiểm tra yêu cầu ký tay/đóng dấu (nếu khai hải quan hoặc L/C đòi hỏi bản gốc có chữ ký) và ghi rõ Country of Origin.', 'Lưu bản PDF và file gốc có dấu ngày phát hành để đồng bộ dữ liệu khi truyền tờ khai VNACCS và xin C/O.') }
)
$Rules = @(
    'Luôn đảm bảo: Net Weight (NW) < Gross Weight (GW) (trừ hàng lỏng/khí không bao bì, nhưng vẫn phải logic).',
    'Tổng CBM = Tổng (Dài x Rộng x Cao theo mét x Số kiện cùng kích thước).',
    'Trong giao dịch L/C, Commercial Invoice bắt buộc phải do người thụ hưởng (Beneficiary) phát hành và đứng tên người mở L/C (Applicant).'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Lập Commercial Invoice và Packing List chuẩn xuất nhập khẩu'
            Category = 'Xuất Nhập Khẩu, Hải quan & Logistics'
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
