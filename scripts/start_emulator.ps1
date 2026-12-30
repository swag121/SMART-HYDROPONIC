# Skrip: start_emulator.ps1
# Tujuan: Menjalankan MySQL check + Laravel + emulator + Flutter untuk Android Studio (emulator)
# ATURAN KEAMANAN: tidak restart MySQL, tidak ubah datadir, tidak membuat/hapus database.
# Jalankan:  powershell -ExecutionPolicy Bypass -File scripts\start_emulator.ps1

$emulatorId  = "emulator-5554"
$adbPath     = "C:\development\android-sdk\platform-tools\adb.exe"
$flutterPath = "C:\development\flutter\bin\flutter.bat"
$projectRoot = Split-Path -Parent $PSScriptRoot
$laravelPath = Join-Path $projectRoot "backend"
$mysqlExe    = "C:\laragon\bin\mysql\mysql-8.0.30-winx64\bin\mysql.exe"   # satu-satunya yang punya mysqld.exe; datadir berisi smart_hydroponic
$phpExe      = "C:\laragon\bin\php\php-8.4.24-nts-Win32-vs17-x64\php.exe"  # punya ekstensi intl; php di PATH bisa tanpa intl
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

function Wait-EmulatorBoot([int]$timeoutSec) {
    # $true bila sys.boot_completed=1. $false bila timeout ATAU device tertahan 'offline'
    # (resume snapshot cepat-boot bisa macet: emulator hidup, tamu tidak pernah boot).
    $mulai = Get-Date
    $offlineSejak = $null
    while (((Get-Date) - $mulai).TotalSeconds -lt $timeoutSec) {
        Start-Sleep -Seconds 2
        $baris = (& $adbPath devices) | Where-Object { $_ -like "$emulatorId*" }
        if ($baris -match "\soffline$") {
            if (-not $offlineSejak) { $offlineSejak = Get-Date }
            elseif (((Get-Date) - $offlineSejak).TotalSeconds -gt 45) { return $false }
            continue
        }
        if ($baris -match "\sdevice$") {
            $offlineSejak = $null
            $boot = (& $adbPath -s $emulatorId shell getprop sys.boot_completed 2>$null) -join ""
            if ($boot.Trim() -eq "1") { return $true }
        }
    }
    return $false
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

# 0. Satu instance saja: dua flutter/gradle sekaligus membuat flutter.bat gagal senyap
#    (lock bin\cache\engine.stamp) sehingga emulator jalan tapi aplikasi tidak pernah dipasang.
$mutex = New-Object System.Threading.Mutex($false, "Global\SmartHydroEmulatorStartup")
if (-not $mutex.WaitOne(0)) {
    Write-Host "[INFO] Startup SmartHydro sudah berjalan di jendela lain. Keluar tanpa menjalankan flutter kedua." -ForegroundColor Yellow
    exit 0
}
$sisa = Get-CimInstance Win32_Process -Filter "Name='dart.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -like "*SMART-HYDROPONIC*" }
foreach ($p in $sisa) {
    Write-Host "[INFO] Menghentikan sisa flutter run (PID $($p.ProcessId)) yang memegang lock flutter." -ForegroundColor Yellow
    Stop-Process -Id $p.ProcessId -Force -ErrorAction SilentlyContinue
}

# Sesi flutter test/drive melepas APK dari emulator saat selesai (pernah terjadi 17 Des).
# Tidak dihentikan otomatis: bisa milik pekerjaan lain. Hanya diperingatkan.
$uji = Get-CimInstance Win32_Process -Filter "Name='dart.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -match 'flutter_tools\.snapshot"?\s+(test|drive)' }
if ($uji) {
    Write-Host "[PERINGATAN] Ada sesi flutter test/drive berjalan (PID $($uji.ProcessId -join ', '))." -ForegroundColor Yellow
    Write-Host "  Sesi itu bisa melepas aplikasi dari emulator setelah selesai. Tutup dulu bila aplikasi tiba-tiba hilang." -ForegroundColor Yellow
}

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
$myIni = "C:\laragon\bin\mysql\mysql-8.0.30-winx64\my.ini"
if (Test-Path $myIni) {
    $iniLine = Get-Content $myIni | Where-Object { $_ -match "^\s*datadir\s*=" } | Select-Object -First 1
    if ($iniLine) {
        $iniDir = ($iniLine -replace "^\s*datadir\s*=\s*", "").Trim().Trim('"').Replace("/", "\").TrimEnd("\")
        $liveDir = $db.Datadir.Replace("\\", "\").Replace("/", "\").TrimEnd("\")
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
Write-Host "[CEK] PHP Laragon + ekstensi intl..."
if (-not (Test-Path $phpExe)) {
    Write-Host "[GAGAL] php.exe tidak ditemukan: $phpExe" -ForegroundColor Red
    exit 1
}
$intl = (& $phpExe -r "echo extension_loaded('intl')?'1':'0';" 2>&1) -join ""
if ($intl.Trim() -ne "1") {
    Write-Host "[GAGAL] Ekstensi intl TIDAK aktif di $phpExe." -ForegroundColor Red
    Write-Host "  Tanpa intl endpoint data balas 503. Aktifkan extension=intl di php.ini Laragon." -ForegroundColor Yellow
    exit 1
}
Write-Host "[OK] PHP 8.2 Laragon + intl aktif." -ForegroundColor Green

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
try {
    $api = Invoke-WebRequest -Uri "http://127.0.0.1:8000/api/auth/me" -UseBasicParsing -TimeoutSec 10
    $apiCode = [int]$api.StatusCode
} catch { $apiCode = [int]$_.Exception.Response.StatusCode }
if ($apiCode -ne 401) {
    Write-Host "[GAGAL] API /api/auth/me balas $apiCode (harus 401 tanpa token). Periksa PHP intl & artisan serve." -ForegroundColor Red
    exit 1
}
Write-Host "[OK] Laravel aktif di port 8000, API menjawab (401 tanpa token = benar)." -ForegroundColor Green

# 3. Emulator Android
Write-Host "[CEK] Emulator Android..."
if (-not (Test-Path $adbPath)) {
    Write-Host "[GAGAL] adb.exe tidak ditemukan: $adbPath" -ForegroundColor Red
    exit 1
}
$online = (& $adbPath devices) | Where-Object { $_ -match "^\S+\s+device$" }
if (-not ($online | Where-Object { $_ -like "*$emulatorId*" })) {
    Write-Host "[INFO] $emulatorId belum online. Mencoba start AVD..." -ForegroundColor Yellow
    $emulatorExe = "C:\development\android-sdk\emulator\emulator.exe"
    $avdName = $null
    if (Test-Path $emulatorExe) {
        $avds = & $emulatorExe -list-avds 2>$null
        if ($avds) { $avdName = @($avds)[0] }
    }
    if ($avdName) {
        Write-Host "[INFO] Menjalankan AVD '$avdName'..." -ForegroundColor Yellow
        Start-Process -FilePath $emulatorExe -ArgumentList "-avd",$avdName
        Write-Host "[INFO] Menunggu emulator boot (maks 240 detik)..." -ForegroundColor Yellow
        if (-not (Wait-EmulatorBoot 240)) {
            # snapshot cepat-boot bisa menggantung (emulator hidup, device 'offline' selamanya).
            Write-Host "[INFO] Boot cepat macet. Tutup emulator, lalu boot dingin (data aplikasi tetap)..." -ForegroundColor Yellow
            & $adbPath -s $emulatorId emu kill 2>$null | Out-Null
            Start-Sleep -Seconds 6
            Start-Process -FilePath $emulatorExe -ArgumentList "-avd",$avdName,"-no-snapshot-load"
            Write-Host "[INFO] Menunggu boot dingin (maks 300 detik)..." -ForegroundColor Yellow
            if (-not (Wait-EmulatorBoot 300)) {
                Write-Host "[GAGAL] Emulator tidak selesai boot dalam batas waktu (cepat-boot maupun boot dingin)." -ForegroundColor Red
                Write-Host "  Buka Android Studio > Device Manager, jalankan AVD manual, lalu ulangi skrip." -ForegroundColor Yellow
                Write-Host "  Jangan Wipe Data: aplikasi dan sesi login ada di dalam AVD." -ForegroundColor Yellow
                exit 1
            }
        }
        # boot_completed bisa lebih awal dari package manager; install akan gagal kalau belum siap
        for ($i = 0; $i -lt 30; $i++) {
            if ((& $adbPath -s $emulatorId shell pm list packages android 2>$null) -match "package:android") { break }
            Start-Sleep -Seconds 1
        }
    } else {
        Write-Host "[GAGAL] Tidak ada AVD yang bisa dijalankan." -ForegroundColor Red
        Write-Host "  Buat/jalankan AVD lewat Android Studio Device Manager, lalu ulangi skrip." -ForegroundColor Yellow
        exit 1
    }
}
Write-Host "[OK] Emulator $emulatorId online." -ForegroundColor Green
if (-not ((& $adbPath -s $emulatorId shell ping -c1 -W2 10.0.2.2 2>&1) -match "1 received")) {
    Write-Host "[PERINGATAN] Emulator tidak bisa ping host 10.0.2.2 - aplikasi mungkin gagal akses API." -ForegroundColor Yellow
}

# 4. Flutter
if (-not (Test-Path $flutterPath)) {
    Write-Host "[GAGAL] flutter.bat tidak ditemukan: $flutterPath" -ForegroundColor Red
    exit 1
}
Write-Host "[FLUTTER] API_BASE_URL=$apiBaseUrl" -ForegroundColor Cyan
$env:ANDROID_HOME = "C:\development\android-sdk"
$env:ANDROID_SDK_ROOT = "C:\development\android-sdk"
$env:JAVA_HOME = "C:\development\jdk-17"
$env:Path = "C:\development\flutter\bin;C:\development\android-sdk\platform-tools;C:\development\jdk-17\bin;$env:Path"
$appDir  = Join-Path $projectRoot "mobile_app"
$apkPath = Join-Path $appDir "build\app\outputs\flutter-apk\app-debug.apk"
$appId   = "com.example.mobile_app"
Set-Location $appDir

# Paket diperiksa lewat ADB. Sudah terpasang -> langsung buka (data login tetap).
# Belum terpasang -> build + install -r (reinstall tidak menghapus data).
$terpasang = (& $adbPath -s $emulatorId shell pm list packages $appId 2>$null) -match "package:$appId"
if ($terpasang) {
    Write-Host "[OK] APK sudah terpasang di emulator - tidak build ulang, data login dipertahankan." -ForegroundColor Green
} else {
    Write-Host "[INFO] APK belum terpasang. Build + instal..." -ForegroundColor Yellow
    & $flutterPath build apk --debug --dart-define="API_BASE_URL=$apiBaseUrl" 2>&1 | Select-Object -Last 3
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $apkPath)) {
        Write-Host "[GAGAL] Build APK gagal. Startup dihentikan (aplikasi lama di emulator TIDAK dihapus)." -ForegroundColor Red
        exit 1
    }
    Write-Host "[OK] APK siap: $apkPath" -ForegroundColor Green
    $inst = & $adbPath -s $emulatorId install -r $apkPath 2>&1
    if (($inst -join " ") -notmatch "Success") {
        Write-Host "[GAGAL] Instalasi APK gagal: $($inst -join ' ')" -ForegroundColor Red
        exit 1
    }
    Write-Host "[OK] APK terpasang (data aplikasi dipertahankan)." -ForegroundColor Green
}

# -S = mulai dari task bersih, supaya tidak mewarisi layar galeri/tab dari sesi sebelumnya
& $adbPath -s $emulatorId shell am start -S -W -n "$appId/.MainActivity" 2>&1 | Out-Null

# Verifikasi: aplikasi benar-benar di depan layar, bukan hanya terpasang
$tampil = $false
for ($i = 0; $i -lt 30; $i++) {
    Start-Sleep -Seconds 1
    $top = (& $adbPath -s $emulatorId shell dumpsys activity activities 2>$null) | Select-String -Pattern "topResumedActivity.*$appId"
    if ($top -and (& $adbPath -s $emulatorId shell pidof $appId 2>$null)) { $tampil = $true; break }
}
if (-not $tampil) {
    Write-Host "[GAGAL] Aplikasi tidak tampil di depan layar. Cek: adb -s $emulatorId logcat -d | Select-String mobile_app" -ForegroundColor Red
    exit 1
}
Write-Host "[OK] Aplikasi SmartHydro berjalan di depan layar emulator." -ForegroundColor Green
Write-Host "SMART HYDROPONIC SIAP. Aplikasi tampil (halaman login bila belum ada sesi, beranda bila sudah login)." -ForegroundColor Cyan
Write-Host "Untuk hot reload saat ngoding: flutter run -d $emulatorId --dart-define=API_BASE_URL=$apiBaseUrl" -ForegroundColor DarkGray
