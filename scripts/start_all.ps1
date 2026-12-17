#!/usr/bin/env pwsh
# Skrip: start_all.ps1
# Tujuan: satu pintu masuk startup (backend + emulator + aplikasi).
# Semua langkah ada di start_emulator.ps1 supaya tidak ada dua jalur `flutter run` yang saling mengunci:
# dua proses flutter sekaligus membuat lock bin\cache\engine.stamp bentrok dan aplikasi tidak pernah dipasang.

& (Join-Path $PSScriptRoot "start_emulator.ps1")
exit $LASTEXITCODE
