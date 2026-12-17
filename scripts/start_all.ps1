#!/usr/bin/env pwsh

# Konfigurasi
$emulatorId = "emulator-5554"
$adbPath = "C:\Users\ASUS\AppData\Local\Android\Sdk\platform-tools\adb.exe"
$flutterPath = "C:\development\flutter\bin\flutter.bat"
$projectRoot = "D:\SMART-HYDROPONIC"

# Fungsi untuk memeriksa port
function Test-Port($port) {
    $tcpClient = New-Object Net.Sockets.TcpClient
    try {
        $tcpClient.Connect("127.0.0.1", $port)
        $true
    } catch {
        $false
    } finally {
        $tcpClient.Dispose()
    }
}

# 1. Jalankan backend
Write-Host "[1/4] Menjalankan MySQL + Laravel..."
& "$projectRoot\scripts\start_backend.bat"

# Tunggu port 8000 siap
$laravelUp = $false
for ($i=0; $i -lt 10; $i++) {
    if (Test-Port 8000) {
        $laravelUp = $true
        break
    }
    Start-Sleep -Seconds 2
}
if (-not $laravelUp) {
    throw "Laravel tidak siap dalam 20 detik."
}

# 2. Jalankan ADB Reverse
Write-Host "[2/4] Menjalankan ADB Reverse..."
if (-not (Test-Path $adbPath)) {
    throw "ADB tidak ditemukan di $adbPath"
}
# Hentikan reverse yang sudah ada
& $adbPath -s $emulatorId reverse --remove-all 2>$null
# Tambahkan reverse untuk port 8000
& $adbPath -s $emulatorId reverse tcp:8000 tcp:8000

# 3. Jalankan Flutter
Write-Host "[3/4] Menjalankan Flutter..."
if (-not (Test-Path $flutterPath)) {
    throw "Flutter tidak ditemukan di $flutterPath"
}
$apiBaseUrl = "http://127.0.0.1:8000/api"   # port 8000 sudah di-reverse ke host lewat adb reverse
Set-Location -Path $projectRoot\mobile_app
& $flutterPath run -d $emulatorId --dart-define="API_BASE_URL=$apiBaseUrl"

# 4. Verifikasi akses emulator ke Laravel
Write-Host "[4/4] Memverifikasi akses emulator..."
$attempts = 0
while ($attempts -lt 5) {
    try {
        $response = Invoke-RestMethod -Uri "http://127.0.0.1:8000/api/auth/me" -Method Get -TimeoutSec 5
        if ($response.message -eq "Unauthenticated.") {
            Write-Host "[VERIFIKASI] Emulator dapat mengakses Laravel (401 Unauthenticated)."
            break
        } else {
            Write-Host "Respons tidak terduga: $($response)"
        }
    } catch [System.Net.WebException] {
        if ($_.Exception.Response) {
            $status = $_.Exception.Response.StatusCode
            if ($status -eq 401) {
                Write-Host "[VERIFIKASI] Emulator dapat mengakses Laravel (401 Unauthenticated)."
                break
            } else {
                Write-Host "Status kode tidak terduga: $status"
            }
        } else {
            Write-Host "Gagal mengakses Laravel: $($_.Exception.Message)"
        }
    } catch {
        Write-Host "Gagal mengakses Laravel: $($_.Exception.Message)"
    }
    $attempts++
    if ($attempts -lt 5) {
        Start-Sleep -Seconds 2
    }
}
if ($attempts -ge 5) {
    throw "Emulator tidak dapat mengakses Laravel dalam 5 percobaan."
}

Write-Host "SMART HYDROPONIC SIAP! Buka emulator dan coba login."
