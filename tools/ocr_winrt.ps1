$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$null = [Windows.Storage.StorageFile,Windows.Storage,ContentType=WindowsRuntime]
$null = [Windows.Media.Ocr.OcrEngine,Windows.Foundation,ContentType=WindowsRuntime]
$null = [Windows.Graphics.Imaging.BitmapDecoder,Windows.Graphics.Imaging,ContentType=WindowsRuntime]

$asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
    $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
})[0]

function Await($WinRtTask, [Type]$ResultType) {
    $asTask = $asTaskGeneric.MakeGenericMethod($ResultType)
    $netTask = $asTask.Invoke($null, @($WinRtTask))
    $netTask.Wait(-1) | Out-Null
    $netTask.Result
}

$langs = [Windows.Media.Ocr.OcrEngine]::AvailableRecognizerLanguages
Write-Output ("ENGINES: " + (($langs | ForEach-Object { $_.LanguageTag }) -join ','))
$engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
if ($null -eq $engine) {
    Write-Output "ENGINE: null (tidak ada bahasa OCR terpasang)"
    exit 0
}
Write-Output ("ENGINE: " + $engine.RecognizerLanguage.LanguageTag + " maxdim=" + $engine.MaxImageDimension)

foreach ($path in $args) {
    # WinRT GetFileFromPathAsync menolak path bergaris miring di build Windows ini.
    $path = $path.Replace('/', '\')
    Write-Output ("--- proses: " + $path)
    try {
      $file = Await ([Windows.Storage.StorageFile]::GetFileFromPathAsync($path)) ([Windows.Storage.StorageFile])
    } catch {
      Write-Output ("  GAGAL buka file: " + $_.Exception.InnerException.Message)
      continue
    }
    $stream = Await ($file.OpenAsync([Windows.Storage.FileAccessMode]::Read)) ([Windows.Storage.Streams.IRandomAccessStream])
    $decoder = Await ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($stream)) ([Windows.Graphics.Imaging.BitmapDecoder])
    $bitmap = Await ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
    $result = Await ($engine.RecognizeAsync($bitmap)) ([Windows.Media.Ocr.OcrResult])
    Write-Output ("=== " + (Split-Path $path -Leaf))
    foreach ($line in $result.Lines) {
        $w = ""
        foreach ($word in $line.Words) { $w += $word.Text + " " }
        $yy = $line.Words[0].BoundingRect.Y
        $xx = $line.Words[0].BoundingRect.X
        $n = $line.Words.Count
        Write-Output ("  [y=" + [string]$yy + " x=" + [string]$xx + " n=" + [string]$n + "] " + $w.Trim())
    }
    $stream.Dispose()
}
