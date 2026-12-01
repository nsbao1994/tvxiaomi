Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

# Cấu hình link tải mặc định (Sửa link GitHub của bạn tại đây)
$ADB_URL = "https://dl.google.com/android/repository/platform-tools-latest-windows.zip"
$ATV_LAUNCHER_URL = "https://github.com/nsbao1994/tvxiaomi/raw/main/atvlauncher.apk"
$MORELOCALE_URL = "https://github.com/nsbao1994/tvxiaomi/raw/main/morelocale2.apk"
$KEYBOARD_URL = "https://github.com/nsbao1994/tvxiaomi/raw/main/keyboard_tv.apk"

$WorkDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $WorkDir

# Tạo cửa sổ chính
$form = New-Object System.Windows.Forms.Form
$form.Text = "Công Cụ Cài Đặt & Việt Hóa Xiaomi Mi TV 4X (Android 6)"
$form.Size = New-Object System.Drawing.Size(540, 520)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedDialog"
$form.MaximizeBox = $false
$form.Font = New-Object System.Drawing.Font("Segoe UI", 9.5)

# Nhóm kết nối TV
$grpConnect = New-Object System.Windows.Forms.GroupBox
$grpConnect.Text = "1. Kết Nối Tới TV Xiaomi 4X (Qua Wi-Fi / LAN)"
$grpConnect.Location = New-Object System.Drawing.Point(15, 15)
$grpConnect.Size = New-Object System.Drawing.Size(495, 75)
$form.Controls.Add($grpConnect)

$lblIP = New-Object System.Windows.Forms.Label
$lblIP.Text = "Địa chỉ IP TV:"
$lblIP.Location = New-Object System.Drawing.Point(15, 32)
$lblIP.AutoSize = $true
$grpConnect.Controls.Add($lblIP)

$txtIP = New-Object System.Windows.Forms.TextBox
$txtIP.Location = New-Object System.Drawing.Point(105, 29)
$txtIP.Size = New-Object System.Drawing.Size(180, 25)
$txtIP.Text = "192.168.1."
$grpConnect.Controls.Add($txtIP)

$btnConnect = New-Object System.Windows.Forms.Button
$btnConnect.Text = "Kết Nối ADB"
$btnConnect.Location = New-Object System.Drawing.Point(300, 27)
$btnConnect.Size = New-Object System.Drawing.Size(175, 30)
$btnConnect.BackColor = [System.Drawing.Color]::FromArgb(0, 120, 215)
$btnConnect.ForeColor = [System.Drawing.Color]::White
$btnConnect.FlatStyle = "Flat"
$grpConnect.Controls.Add($btnConnect)

# Nhóm chức năng
$grpActions = New-Object System.Windows.Forms.GroupBox
$grpActions.Text = "2. Các Chức Năng Cài Đặt & Việt Hóa"
$grpActions.Location = New-Object System.Drawing.Point(15, 100)
$grpActions.Size = New-Object System.Drawing.Size(495, 185)
$form.Controls.Add($grpActions)

$btnAutoGit = New-Object System.Windows.Forms.Button
$btnAutoGit.Text = "1. Tự Động Tải APK Từ GitHub && Cài Lên TV"
$btnAutoGit.Location = New-Object System.Drawing.Point(15, 28)
$btnAutoGit.Size = New-Object System.Drawing.Size(465, 34)
$grpActions.Controls.Add($btnAutoGit)

$btnInstallLocal = New-Object System.Windows.Forms.Button
$btnInstallLocal.Text = "2. Cài Các File .APK Có Sẵn Trong Thư Mục"
$btnInstallLocal.Location = New-Object System.Drawing.Point(15, 68)
$btnInstallLocal.Size = New-Object System.Drawing.Size(228, 34)
$grpActions.Controls.Add($btnInstallLocal)

$btnLocale = New-Object System.Windows.Forms.Button
$btnLocale.Text = "3. Cấp Quyền Tiếng Việt (MoreLocale 2)"
$btnLocale.Location = New-Object System.Drawing.Point(252, 68)
$btnLocale.Size = New-Object System.Drawing.Size(228, 34)
$grpActions.Controls.Add($btnLocale)

$btnDisableStock = New-Object System.Windows.Forms.Button
$btnDisableStock.Text = "4. Tắt Launcher Gốc (Dùng ATV Launcher)"
$btnDisableStock.Location = New-Object System.Drawing.Point(15, 108)
$btnDisableStock.Size = New-Object System.Drawing.Size(228, 34)
$grpActions.Controls.Add($btnDisableStock)

$btnEnableStock = New-Object System.Windows.Forms.Button
$btnEnableStock.Text = "5. Khôi Phục Launcher Gốc Xiaomi"
$btnEnableStock.Location = New-Object System.Drawing.Point(252, 108)
$btnEnableStock.Size = New-Object System.Drawing.Size(228, 34)
$grpActions.Controls.Add($btnEnableStock)

$btnReboot = New-Object System.Windows.Forms.Button
$btnReboot.Text = "Khởi Động Lại TV (Reboot)"
$btnReboot.Location = New-Object System.Drawing.Point(15, 146)
$btnReboot.Size = New-Object System.Drawing.Size(465, 28)
$grpActions.Controls.Add($btnReboot)

# Khung Log trạng thái
$lblLog = New-Object System.Windows.Forms.Label
$lblLog.Text = "Nhật ký thực thi:"
$lblLog.Location = New-Object System.Drawing.Point(15, 295)
$lblLog.AutoSize = $true
$form.Controls.Add($lblLog)

$txtLog = New-Object System.Windows.Forms.TextBox
$txtLog.Multiline = $true
$txtLog.ScrollBars = "Vertical"
$txtLog.ReadOnly = $true
$txtLog.Location = New-Object System.Drawing.Point(15, 318)
$txtLog.Size = New-Object System.Drawing.Size(495, 145)
$txtLog.BackColor = [System.Drawing.Color]::FromArgb(30, 30, 30)
$txtLog.ForeColor = [System.Drawing.Color]::LightGreen
$txtLog.Font = New-Object System.Drawing.Font("Consolas", 9)
$form.Controls.Add($txtLog)

function Write-Log($msg) {
    $txtLog.AppendText("[$((Get-Date).ToString('HH:mm:ss'))] $msg`r`n")
    $txtLog.ScrollToCaret()
    [System.Windows.Forms.Application]::DoEvents()
}

function Ensure-ADB {
    if (-not (Test-Path "$WorkDir\adb.exe")) {
        Write-Log "Chưa có adb.exe. Đang tự động tải từ Google..."
        try {
            Invoke-WebRequest -Uri $ADB_URL -OutFile "$WorkDir\platform-tools.zip" -UseBasicParsing
            Write-Log "Đang giải nén công cụ ADB..."
            Expand-Archive -Path "$WorkDir\platform-tools.zip" -DestinationPath "$WorkDir" -Force
            Copy-Item "$WorkDir\platform-tools\adb.exe" "$WorkDir" -Force
            Copy-Item "$WorkDir\platform-tools\AdbWinApi.dll" "$WorkDir" -Force
            Copy-Item "$WorkDir\platform-tools\AdbWinUsbApi.dll" "$WorkDir" -Force
            Remove-Item "$WorkDir\platform-tools" -Recurse -Force
            Remove-Item "$WorkDir\platform-tools.zip" -Force
            Write-Log "Cài đặt ADB thành công!"
        } catch {
            Write-Log "LỖI tải ADB: $_"
            return $false
        }
    }
    return $true
}

# Sự kiện nút Kết nối
$btnConnect.Add_Click({
    $ip = $txtIP.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($ip) -or $ip -eq "192.168.1.") {
        [System.Windows.Forms.MessageBox]::Show("Vui lòng nhập đầy đủ địa chỉ IP của TV!", "Thiếu thông tin", "OK", "Warning")
        return
    }
    if (-not (Ensure-ADB)) { return }
    Write-Log "Đang kết nối tới $ip:5555 ..."
    & "$WorkDir\adb.exe" disconnect | Out-Null
    $res = & "$WorkDir\adb.exe" connect "$ip`:5555"
    Write-Log $res
    Write-Log "LƯU Ý: Nhìn lên màn hình TV và bấm OK nếu hiện bảng hỏi Allow USB Debugging!"
})

# Sự kiện nút 1: Tải từ GitHub & Cài
$btnAutoGit.Add_Click({
    $ip = $txtIP.Text.Trim()
    if (-not (Ensure-ADB)) { return }
    Write-Log "Đang tải các file APK từ GitHub..."
    $files = @{
        "atvlauncher.apk" = $ATV_LAUNCHER_URL
        "morelocale2.apk" = $MORELOCALE_URL
        "keyboard_tv.apk" = $KEYBOARD_URL
    }
    foreach ($name in $files.Keys) {
        try {
            Write-Log "Đang tải $name..."
            Invoke-WebRequest -Uri $files[$name] -OutFile "$WorkDir\$name" -UseBasicParsing
            Write-Log "Đang cài đặt $name lên TV..."
            $out = & "$WorkDir\adb.exe" -s "$ip`:5555" install -r "$WorkDir\$name"
            Write-Log "$name -> $out"
        } catch {
            Write-Log "Lỗi với $name : Kiểm tra lại link GitHub trong file .ps1"
        }
    }
    Write-Log "Hoàn tất quá trình tải và cài đặt!"
})

# Sự kiện nút 2: Cài APK có sẵn
$btnInstallLocal.Add_Click({
    $ip = $txtIP.Text.Trim()
    if (-not (Ensure-ADB)) { return }
    $apks = Get-ChildItem -Path $WorkDir -Filter "*.apk"
    if ($apks.Count -eq 0) {
        Write-Log "Không tìm thấy file .apk nào trong thư mục hiện tại."
        return
    }
    foreach ($apk in $apks) {
        Write-Log "Đang cài đặt $($apk.Name)..."
        $out = & "$WorkDir\adb.exe" -s "$ip`:5555" install -r $apk.FullName
        Write-Log "$($apk.Name) -> $out"
    }
    Write-Log "Đã cài xong tất cả file APK!"
})

# Sự kiện nút 3: Cấp quyền tiếng Việt
$btnLocale.Add_Click({
    $ip = $txtIP.Text.Trim()
    if (-not (Ensure-ADB)) { return }
    Write-Log "Đang cấp quyền CHANGE_CONFIGURATION cho MoreLocale 2..."
    $out = & "$WorkDir\adb.exe" -s "$ip`:5555" shell pm grant jp.co.c_lis.ccl.morelocale android.permission.CHANGE_CONFIGURATION
    Write-Log "Kết quả: $out (Nếu trống là thành công). Hãy mở MoreLocale 2 trên TV và chọn Vietnamese."
})

# Sự kiện nút 4: Tắt Launcher gốc
$btnDisableStock.Add_Click({
    $ip = $txtIP.Text.Trim()
    $confirm = [System.Windows.Forms.MessageBox]::Show("Bạn chắc chắn đã cài thành công ATV Launcher trước khi tắt giao diện gốc của Xiaomi?", "Xác nhận", "YesNo", "Warning")
    if ($confirm -eq "Yes") {
        $out = & "$WorkDir\adb.exe" -s "$ip`:5555" shell pm disable-user --user 0 com.mitv.tvhome
        Write-Log "Đã tắt Launcher gốc: $out"
    }
})

# Sự kiện nút 5: Bật lại Launcher gốc
$btnEnableStock.Add_Click({
    $ip = $txtIP.Text.Trim()
    $out = & "$WorkDir\adb.exe" -s "$ip`:5555" shell pm enable com.mitv.tvhome
    Write-Log "Đã khôi phục Launcher gốc: $out"
})

# Sự kiện nút Reboot
$btnReboot.Add_Click({
    $ip = $txtIP.Text.Trim()
    Write-Log "Đang gửi lệnh khởi động lại TV..."
    & "$WorkDir\adb.exe" -s "$ip`:5555" reboot
})

[void]$form.ShowDialog()
