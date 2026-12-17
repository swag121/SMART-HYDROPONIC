# Skrip: start_emulator.ps1
# Tujuan: Menjalankan MySQL check + Laravel + emulator + Flutter untuk Android Studio (emulator)
# ATURAN KEAMANAN: tidak restart MySQL, tidak ubah datadir, tidak membuat/hapus database.
# Jalankan:  powershell -ExecutionPolicy Bypass -File scripts\start_emulator.ps1

$emulatorId  = "emulator-5554"
$adbPath     = "C:\Users\ASUS\AppData\Local\Android\Sdk\platform-tools\adb.exe"
$flutterPath = "C:\development\flutter\bin\flutter.bat"
$projectRoot = "D:\SMART-HYDROPONIC"
$laravelPath = "D:\SMART-HYDROPONIC\backend"
$mysqlExe    = "D:\Laragon\bin\mysql\mysql-8.4.3-winx64\bin\mysql.exe"
$phpExe      = "D:\Laragon\bin\php\php-8.2.36\php.exe"   # punya ekstensi intl; php di PATH (XAMPP 8.2.12) tidak
$apiBaseUrl  = "http://10.0.2.2:8000/api"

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
    # Verifikasi database ada dan bisa diakses. TIDAK mengubah apa pun.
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

Write-Host "=== START EMULATOR & FLUTTER (SmartHydro) ===" -ForegroundColor Cyan

# 1. MySQL + database
Write-Host "[CEK] MySQL dan database..."
if (-not (Get-Process -Name "mysqld" -ErrorAction SilentlyContinue)) {
    Write-Host "[GAGAL] MySQL tidak berjalan." -ForegroundColor Red
    Write-Host "  Hidupkan MySQL lewat Laragon, lalu jalankan skrip ini lagi." -ForegroundColor Yellow
    Write-Host "  Skrip ini TIDAK akan merestart MySQL (sesuai aturan keamanan)." -ForegroundColor Yellow
    exit 1
}
if (-not (Test-Port 3306)) {
    Write-Host "[GAGAL] Port 3306 tidak menerima koneksi. Startup dihentikan." -ForegroundColor Red
    exit 1
}
$db = Test-Database
if (-not $db.Ok) {
    Write-Host "[GAGAL] $($db.Reason)" -ForegroundColor Red
    Write-Host "  Startup DIHENTIKAN. Periksa datadir/my.ini atau hidupkan instance MySQL yang benar." -ForegroundColor Yellow
    Write-Host "  Jangan membuat database baru tanpa persetujuan." -ForegroundColor Yellow
    exit 1
}
Write-Host "[OK] MySQL jalan. Database '$($db.Database)' tersedia." -ForegroundColor Green
Write-Host "     datadir aktif: $($db.Datadir)" -ForegroundColor DarkGray

# 1b. Bandingkan datadir aktif dengan my.ini (read-only, tidak mengubah apa pun)
$myIni = "D:\Laragon\bin\mysql\mysql-8.4.3-winx64\my.ini"
if (Test-Path $myIni) {
    $iniLine = Get-Content $myIni | Where-Object { $_ -match "^\s*datadir\s*=" } | Select-Object -First 1
    if ($iniLine) {
        $iniDir = ($iniLine -replace "^\s*datadir\s*=\s*", "").Trim().Trim('"').Replace("/", "\").TrimEnd("\")
        $liveDir = $db.Datadir.Replace("/", "\").TrimEnd("\")
        if ($iniDir -and ($liveDir -ne $iniDir)) {
            Write-Host "[PERINGATAN KONFIGURASI] datadir di my.ini BEDA dengan datadir MySQL yang aktif." -ForegroundColor Red
            Write-Host "  my.ini   : $iniDir" -ForegroundColor Yellow
            Write-Host "  aktif    : $liveDir" -ForegroundColor Yellow
            Write-Host "  Artinya: setelah MySQL di-restart, ia bisa menunjuk datadir lain." -ForegroundColor Yellow
            Write-Host "  Jangan restart MySQL / ubah datadir tanpa persetujuan. Laporkan ke pemilik proyek." -ForegroundColor Yellow
        } else {
            Write-Host "[OK] datadir my.ini konsisten dengan instance aktif." -ForegroundColor Green
        }
    }
}

# 2. Laravel port 8000
Write-Host "[CEK] Laravel port 8000..."
if (-not (Test-Port 8000)) {
    if (Test-Path (Join-Path $laravelPath "artisan")) {
        Write-Host "[INFO] Laravel belum aktif, start di background..." -ForegroundColor Yellow
        Start-Process -FilePath $phpExe -ArgumentList "artisan","serve","--port=8000","--host=127.0.0.1" `
            -WorkingDirectory $laravelPath -WindowStyle Hidden
        for ($i = 0; $i -lt 10; $i++) {
            Start-Sleep -Seconds 1
            if (Test-Port 8000) { break }
        }
    } else {
        Write-Host "[GAGAL] artisan tidak ditemukan di $laravelPath" -ForegroundColor Red
        exit 1
    }
}
if (-not (Test-Port 8000)) {
    Write-Host "[GAGAL] Laravel tidak aktif di port 8000. Startup dihentikan." -ForegroundColor Red
    exit 1
}
Write-Host "[OK] Laravel aktif di port 8000." -ForegroundColor Green

# 3. Emulator Android
Write-Host "[CEK] Emulator Android..."
if (-not (Test-Path $adbPath)) {
    Write-Host "[GAGAL] adb.exe tidak ditemukan: $adbPath" -ForegroundColor Red
    exit 1
}
$online = (& $adbPath devices) | Where-Object { $_ -match "^\S+\s+device$" }
if (-not ($online | Where-Object { $_ -like "*$emulatorId*" })) {
    Write-Host "[INFO] $emulatorId belum online. Mencoba start AVD..." -ForegroundColor Yellow
    $emulatorExe = "C:\Users\ASUS\AppData\Local\Android\Sdk\emulator\emulator.exe"
    $avdName = $null
    if (Test-Path $emulatorExe) {
        $avds = & $emulatorExe -list-avds 2>$null
        if ($avds) { $avdName = @($avds)[0] }
    }
    if ($avdName) {
        Write-Host "[INFO] Menjalankan AVD '$avdName'..." -ForegroundColor Yellow
        Start-Process -FilePath $emulatorExe -ArgumentList "-avd",$avdName -WindowStyle Minimized
        Write-Host "[INFO] Menunggu emulator boot (maks 180 detik)..." -ForegroundColor Yellow
        $booted = $false
        for ($i = 0; $i -lt 90; $i++) {
            Start-Sleep -Seconds 2
            $devs = (& $adbPath devices) | Where-Object { $_ -like "*$emulatorId*device*" }
            if ($devs) {
                $boot = (& $adbPath -s $emulatorId shell getprop sys.boot_completed 2>$null) -join ""
                if ($boot.Trim() -eq "1") { $booted = $true; break }
            }
        }
        if (-not $booted) {
            Write-Host "[GAGAL] Emulator tidak selesai boot dalam batas waktu." -ForegroundColor Red
            Write-Host "  Buka Android Studio > Device Manager, jalankan AVD manual, lalu ulangi skrip." -ForegroundColor Yellow
            exit 1
        }
    } else {
        Write-Host "[GAGAL] Tidak ada AVD yang bisa dijalankan." -ForegroundColor Red
        Write-Host "  Buat/jalankan AVD lewat Android Studio Device Manager, lalu ulangi skrip." -ForegroundColor Yellow
        exit 1
    }
}
Write-Host "[OK] Emulator $emulatorId online." -ForegroundColor Green

# 4. Flutter
if (-not (Test-Path $flutterPath)) {
    Write-Host "[GAGAL] flutter.bat tidak ditemukan: $flutterPath" -ForegroundColor Red
    exit 1
}
Write-Host "[FLUTTER] API_BASE_URL=$apiBaseUrl" -ForegroundColor Cyan
Set-Location (Join-Path $projectRoot "mobile_app")
& $flutterPath run -d $emulatorId --dart-define="API_BASE_URL=$apiBaseUrl"
