# Skrip: start_android_hp.ps1
# Tujuan: Menjalankan Laravel + Flutter untuk HP Android FISIK (Vivo dll) via USB/ADB
# - Mendeteksi IPv4 laptop pada jaringan aktif
# - Mendeteksi perangkat fisik via ADB (bukan emulator)
# - Memakai IP laptop nyata; 10.0.2.2 DILARANG untuk HP fisik
# ATURAN KEAMANAN: tidak restart MySQL, tidak ubah datadir, tidak membuat/hapus database.
# Jalankan:  powershell -ExecutionPolicy Bypass -File scripts\start_android_hp.ps1

$adbPath     = "C:\development\android-sdk\platform-tools\adb.exe"
$flutterPath = "C:\development\flutter\bin\flutter.bat"
$projectRoot = Split-Path -Parent $PSScriptRoot
$laravelPath = Join-Path $projectRoot "backend"
$mysqlExe    = "C:\laragon\bin\mysql\mysql-8.0.30-winx64\bin\mysql.exe"   # satu-satunya yang punya mysqld.exe; datadir berisi smart_hydroponic
$phpExe      = "C:\laragon\bin\php\php-8.4.24-nts-Win32-vs17-x64\php.exe"  # punya ekstensi intl; php 8.3 di Laragon memblokir intl

function Test-Port($port) {
    $c = New-Object Net.Sockets.TcpClient
    try { $c.Connect("127.0.0.1", $port); return $true } catch { return $false } finally { $c.Dispose() }
}

function Get-EnvValue($key) {
    $envFile = Join-Path $laravelPath ".env"
    if (-not (Test-Path $envFile)) { return $null }
    $line = Get-Content $envFile | Where-Object { $_ -match "^\s*$key\s*=" } | Select-Object -First 1
    if (-not $line) { return $null }
    return ($line -replace "^\s*$key\s*=\s*", "").Trim().Trim('"').Trim("'")
}

function Test-Database {
    $dbName = Get-EnvValue "DB_DATABASE"
    $dbHost = Get-EnvValue "DB_HOST"
    $dbPort = Get-EnvValue "DB_PORT"
    if (-not $dbName) { $dbName = "smart_hydroponic" }
    if (-not $dbHost) { $dbHost = "127.0.0.1" }
    if (-not $dbPort) { $dbPort = "3306" }
    if (-not (Test-Path $mysqlExe)) { return @{ Ok = $false; Reason = "mysql.exe tidak ditemukan di $mysqlExe" } }

    $out = & $mysqlExe -u root -h $dbHost -P $dbPort -N -B -e "SELECT COUNT(*) FROM information_schema.schemata WHERE schema_name='$dbName';" 2>&1
    if ($LASTEXITCODE -ne 0) { return @{ Ok = $false; Reason = "Gagal query MySQL: $($out -join ' ')" } }
    if (($out -join "").Trim() -ne "1") { return @{ Ok = $false; Reason = "Database '$dbName' TIDAK ditemukan di MySQL ${dbHost}:${dbPort}" } }

    $datadir = (& $mysqlExe -u root -h $dbHost -P $dbPort -N -B -e "SELECT @@datadir;" 2>&1) -join ""
    return @{ Ok = $true; Database = $dbName; Datadir = $datadir.Trim() }
}

Write-Host "=== START ANDROID HP (FISIK) - SmartHydro ===" -ForegroundColor Cyan

# 1. MySQL + database
Write-Host "[CEK] MySQL dan database..."
if (-not (Get-Process -Name "mysqld" -ErrorAction SilentlyContinue)) {
    Write-Host "[GAGAL] MySQL tidak berjalan. Hidupkan lewat Laragon lalu ulangi." -ForegroundColor Red
    Write-Host "  Skrip ini TIDAK merestart MySQL (sesuai aturan keamanan)." -ForegroundColor Yellow
    exit 1
}
if (-not (Test-Port 3306)) {
    Write-Host "[GAGAL] Port 3306 tidak menerima koneksi. Startup dihentikan." -ForegroundColor Red
    exit 1
}
$db = Test-Database
if (-not $db.Ok) {
    Write-Host "[GAGAL] $($db.Reason)" -ForegroundColor Red
    Write-Host "  Startup DIHENTIKAN. Konfigurasi database tidak cocok." -ForegroundColor Yellow
    exit 1
}
Write-Host "[OK] MySQL jalan. Database '$($db.Database)' tersedia." -ForegroundColor Green
Write-Host "     datadir aktif: $($db.Datadir)" -ForegroundColor DarkGray

# 1b. Bandingkan datadir aktif dengan my.ini (read-only)
$myIni = "C:\laragon\bin\mysql\mysql-8.0.30-winx64\my.ini"
if (Test-Path $myIni) {
    $iniLine = Get-Content $myIni | Where-Object { $_ -match "^\s*datadir\s*=" } | Select-Object -First 1
    if ($iniLine) {
        $iniDir = ($iniLine -replace "^\s*datadir\s*=\s*", "").Trim().Trim('"').Replace("/", "\").TrimEnd("\")
        $liveDir = $db.Datadir.Replace("/", "\").TrimEnd("\")
        if ($iniDir -and ($liveDir -ne $iniDir)) {
            Write-Host "[PERINGATAN KONFIGURASI] datadir my.ini BEDA dengan datadir MySQL aktif." -ForegroundColor Red
            Write-Host "  my.ini: $iniDir" -ForegroundColor Yellow
            Write-Host "  aktif : $liveDir" -ForegroundColor Yellow
            Write-Host "  Jangan restart MySQL / ubah datadir tanpa persetujuan." -ForegroundColor Yellow
        } else {
            Write-Host "[OK] datadir my.ini konsisten dengan instance aktif." -ForegroundColor Green
        }
    }
}

# 2. Laravel port 8000 — untuk HP, bind 0.0.0.0 agar bisa diakses lewat IP LAN
Write-Host "[CEK] Laravel port 8000..."
if (-not (Test-Port 8000)) {
    if (-not (Test-Path (Join-Path $laravelPath "artisan"))) {
        Write-Host "[GAGAL] artisan tidak ditemukan di $laravelPath" -ForegroundColor Red
        exit 1
    }
    Write-Host "[INFO] Laravel belum aktif. Start dengan host 0.0.0.0..." -ForegroundColor Yellow
    Start-Process -FilePath $phpExe -ArgumentList "artisan","serve","--port=8000","--host=0.0.0.0" `
        -WorkingDirectory $laravelPath -WindowStyle Hidden
    for ($i = 0; $i -lt 10; $i++) {
        Start-Sleep -Seconds 1
        if (Test-Port 8000) { break }
    }
}
if (-not (Test-Port 8000)) {
    Write-Host "[GAGAL] Laravel tidak aktif di port 8000. Startup dihentikan." -ForegroundColor Red
    exit 1
}
Write-Host "[OK] Laravel aktif di port 8000." -ForegroundColor Green

# 3. IPv4 laptop pada jaringan aktif
Write-Host "[JARINGAN] Mendeteksi IPv4 laptop..."
$localIP = $null
$candidates = @()
try {
    $candidates = [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() |
        Where-Object { $_.OperationalStatus -eq 'Up' -and $_.NetworkInterfaceType -notin @('Loopback','Tunnel') -and $_.Name -notmatch 'VirtualBox|VMware|Hyper-V|vEthernet' } |
        ForEach-Object { $_.GetIPProperties().UnicastAddresses } |
        Where-Object { $_.Address.AddressFamily -eq 'InterNetwork' } |
        ForEach-Object { $_.Address.IPAddressToString } |
        Where-Object { $_ -notlike "169.254.*" -and $_ -notlike "127.*" -and $_ -notlike "192.168.56.*" }
} catch { }
if (-not $candidates) {
    Write-Host "[GAGAL] Tidak menemukan IPv4 LAN di laptop. Sambungkan Wi-Fi/LAN lalu ulangi." -ForegroundColor Red
    exit 1
}
$localIP = @($candidates)[0]
if (@($candidates).Count -gt 1) {
    Write-Host "[INFO] Kandidat IP: $($candidates -join ', ')" -ForegroundColor Yellow
}
Write-Host "[OK] Memakai IP laptop: $localIP" -ForegroundColor Green

# 4. Deteksi HP fisik via ADB (bukan emulator)
Write-Host "[ADB] Mencari perangkat Android fisik..."
if (-not (Test-Path $adbPath)) {
    Write-Host "[GAGAL] adb.exe tidak ditemukan: $adbPath" -ForegroundColor Red
    exit 1
}
$lines = & $adbPath devices
$physical = @()
$emulators = @()
foreach ($ln in $lines) {
    if ($ln -match "^(\S+)\s+device\b") {
        $serial = $matches[1]
        if ($serial -like "emulator-*") { $emulators += $serial } else { $physical += $serial }
    }
}
if ($physical.Count -eq 0) {
    Write-Host "[GAGAL] Tidak ada HP fisik terdeteksi via ADB." -ForegroundColor Red
    if ($emulators.Count -gt 0) {
        Write-Host "  Yang terdeteksi hanya emulator: $($emulators -join ', ')" -ForegroundColor Yellow
        Write-Host "  Untuk emulator gunakan scripts\start_emulator.ps1." -ForegroundColor Yellow
    }
    Write-Host "  Langkah: aktifkan Developer Options + USB Debugging, sambungkan kabel USB," -ForegroundColor Yellow
    Write-Host "  lalu setujui prompt 'Allow USB debugging' di layar HP." -ForegroundColor Yellow
    Write-Host "  Startup DIHENTIKAN (tidak mengklaim pengujian HP berhasil)." -ForegroundColor Yellow
    exit 1
}
$deviceId = $physical[0]
Write-Host "[OK] HP fisik terdeteksi: $deviceId" -ForegroundColor Green

# 5. Verifikasi API terjangkau dari IP LAN (401 = normal tanpa token)
Write-Host "[CEK] Verifikasi API http://${localIP}:8000/api/auth/me ..."
$apiOK = $false
try {
    $null = Invoke-WebRequest -Uri "http://${localIP}:8000/api/auth/me" -Method Get -TimeoutSec 6 -UseBasicParsing
    $apiOK = $true
} catch {
    if ($_.Exception.Response -and [int]$_.Exception.Response.StatusCode -eq 401) {
        $apiOK = $true
    }
}
if ($apiOK) {
    Write-Host "[OK] API terjangkau dari IP $localIP (401 = butuh login, normal)." -ForegroundColor Green
} else {
    Write-Host "[PERINGATAN] API tidak terjangkau dari http://${localIP}:8000" -ForegroundColor Red
    Write-Host "  Laravel mungkin masih bind 127.0.0.1. Hentikan artisan serve lama, lalu jalankan:" -ForegroundColor Yellow
    Write-Host "    php artisan serve --host=0.0.0.0 --port=8000" -ForegroundColor White
    Write-Host "  Jika masih gagal, izinkan port 8000 di Windows Firewall (jaringan Private)." -ForegroundColor Yellow
    Write-Host "  HP dan laptop juga harus berada di jaringan Wi-Fi yang sama." -ForegroundColor Yellow
    exit 1
}

# 6. Flutter dengan IP laptop nyata (BUKAN 10.0.2.2)
if (-not (Test-Path $flutterPath)) {
    Write-Host "[GAGAL] flutter.bat tidak ditemukan: $flutterPath" -ForegroundColor Red
    exit 1
}
# Env SDK ini dipakai Flutter & Gradle build Android (JDK 17 = syarat AGP proyek ini)
$env:ANDROID_HOME = "C:\development\android-sdk"
$env:ANDROID_SDK_ROOT = "C:\development\android-sdk"
$env:JAVA_HOME = "C:\development\jdk-17"
$env:Path = "C:\development\flutter\bin;C:\development\android-sdk\platform-tools;C:\development\jdk-17\bin;$env:Path"
$apiBaseUrl = "http://${localIP}:8000/api"
Write-Host "[FLUTTER] API_BASE_URL=$apiBaseUrl (IP nyata, bukan 10.0.2.2)" -ForegroundColor Cyan
Set-Location (Join-Path $projectRoot "mobile_app")
& $flutterPath run -d $deviceId --dart-define="API_BASE_URL=$apiBaseUrl"
