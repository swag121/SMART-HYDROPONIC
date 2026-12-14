@echo off
setlocal enabledelayedexpansion
rem SMART HYDROPONIC - jalankan paket backend (MySQL + Laravel API).
rem Tidak menyimpan kredensial: semua kredensial dibaca Laravel dari backend\.env

set "MYD=D:\Laragon\bin\mysql\mysql-8.4.3-winx64"
set "BACKEND=D:\SMART-HYDROPONIC\backend"

tasklist /FI "IMAGENAME eq laragon.exe" 2>nul | find /I "laragon.exe" >nul
if not errorlevel 1 (
  echo [PERINGATAN] Laragon sedang berjalan. Laragon dapat mematikan MySQL yang
  echo              dijalankan script ini. Tutup Laragon bila MySQL tiba-tiba mati.
)

netstat -ano | findstr ":3306" | findstr "LISTENING" >nul
if errorlevel 1 (
  echo [1/2] Menyalakan MySQL ^(datadir D:\Laragon\data\mysql-8^)...
  start "" /B "%MYD%\bin\mysqld.exe" --defaults-file=%MYD%\my.ini
  timeout /t 8 /nobreak >nul
) else (
  echo [1/2] MySQL sudah berjalan di port 3306.
)

netstat -ano | findstr ":8000" | findstr "LISTENING" >nul
if errorlevel 1 (
  echo [2/2] Menyalakan Laravel API di http://0.0.0.0:8000 ...
  start "SMART HYDROPONIC API" /MIN cmd /c "cd /d "%BACKEND%" && php artisan serve --host=0.0.0.0 --port=8000"
  timeout /t 5 /nobreak >nul
) else (
  echo [2/2] Laravel API sudah berjalan di port 8000.
)

echo.
echo Alamat API untuk emulator Android : http://10.0.2.2:8000/api
echo Alamat API untuk HP fisik (LAN)   :
powershell -NoProfile -Command "Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254*' } | ForEach-Object { '   http://' + $_.IPAddress + ':8000/api  (' + $_.InterfaceAlias + ')' }"
echo.
echo Cek cepat: curl http://127.0.0.1:8000/api/auth/me  ^(harus 401 Unauthenticated^)
endlocal
