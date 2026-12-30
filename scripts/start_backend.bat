@echo off
setlocal enabledelayedexpansion
rem SMART HYDROPONIC - jalankan paket backend (MySQL + Laravel API).
rem Tidak menyimpan kredensial: semua kredensial dibaca Laravel dari backend\.env

set "MYD=C:\laragon\bin\mysql\mysql-8.0.30-winx64"
set "MYSQLDATA=C:\laragon\data\mysql-8"
set "BACKEND=C:\Users\MUHAMMAD AYATULLAH\SMART-HYDROPONIC\backend"
rem PHP dipatok: php 8.4.24 Laragon punya ekstensi intl (dibutuhkan Laravel)
set "PHP=C:\laragon\bin\php\php-8.4.24-nts-Win32-vs17-x64\php.exe"
rem pastikan find/timeout memakai versi Windows walau PATH tercemar Git/MSYS
set "PATH=%SystemRoot%\System32;%SystemRoot%;%PATH%"

if not exist "%PHP%" (
  echo [GAGAL] php.exe tidak ditemukan: %PHP%
  echo         Pasang PHP 8.2 x64 di Laragon, atau sesuaikan baris "set PHP=" di script ini.
  goto :fail
)

tasklist /FI "IMAGENAME eq laragon.exe" 2>nul | find /I "laragon.exe" >nul
if not errorlevel 1 (
  echo [INFO] Laragon terdeteksi. Jangan klik "Start All" di Laragon untuk MySQL;
  echo        satu-satunya pengelola MySQL sekarang adalah script ini.
)

netstat -ano | findstr ":3306" | findstr "LISTENING" >nul
if errorlevel 1 (
  echo [1/3] Port 3306 kosong - menyalakan MySQL ^(datadir %MYSQLDATA%^)...
  start "" /B "%MYD%\bin\mysqld.exe" --defaults-file=%MYD%\my.ini --log-error=%MYSQLDATA%\mysqld.log 2>nul
  set /a tries=0
  :waitmysql
  ping -n 3 127.0.0.1 >nul
  set /a tries+=1
  netstat -ano | findstr ":3306" | findstr "LISTENING" >nul
  if errorlevel 1 if !tries! LSS 10 goto waitmysql
  netstat -ano | findstr ":3306" | findstr "LISTENING" >nul
  if errorlevel 1 (
    echo [GAGAL] MySQL tidak mau hidup. Lihat log %MYSQLDATA%\mysqld.log
    goto :fail
  )
) else (
  echo [1/3] MySQL sudah berjalan di port 3306 ^(tidak dijalankan ulang^).
)

echo [2/3] Memeriksa database smart_hydroponic lewat Laravel...
pushd "%BACKEND%"
"%PHP%" artisan migrate:status >nul 2>"%TEMP%\sh_migrate_err.txt"
if errorlevel 1 (
  echo [GAGAL] Laravel tidak bisa memakai database smart_hydroponic:
  type "%TEMP%\sh_migrate_err.txt"
  echo.
  echo         Kemungkinan MySQL jalan dengan datadir yang salah.
  echo         Yang benar %MYSQLDATA% ^(cek baris datadir di
  echo         %MYD%\my.ini^). Tidak ada data yang diubah script ini.
  popd
  goto :fail
)
echo        OK - koneksi database dan migrasi terbaca.

netstat -ano | findstr ":8000" | findstr "LISTENING" >nul
if errorlevel 1 (
  echo [3/3] Menyalakan Laravel API di http://0.0.0.0:8000 ...
  start "SMART HYDROPONIC API" /MIN cmd /c "cd /d "%BACKEND%" && "%PHP%" artisan serve --host=0.0.0.0 --port=8000"
  ping -n 6 127.0.0.1 >nul
) else (
  echo [3/3] Laravel API sudah berjalan di port 8000 ^(tidak dijalankan ulang^).
)
popd

echo.
echo Alamat API untuk emulator Android : http://10.0.2.2:8000/api
echo Alamat API untuk HP fisik (LAN)   :
powershell -NoProfile -Command "Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254*' } | ForEach-Object { '   http://' + $_.IPAddress + ':8000/api  (' + $_.InterfaceAlias + ')' }"
echo.
echo Cek cepat: curl http://127.0.0.1:8000/api/auth/me  ^(harus 401 Unauthenticated^)
endlocal
exit /b 0

:fail
echo.
echo Startup GAGAL - baca pesan di atas. Tidak ada data yang diubah atau dihapus.
endlocal
exit /b 1
