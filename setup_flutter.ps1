$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

Write-Host "Fetching release info..."
$url = "https://storage.googleapis.com/flutter_infra_release/releases/releases_windows.json"
$response = Invoke-RestMethod -Uri $url -UseBasicParsing
$currentRelease = $response.current_release.stable
$release = $response.releases | Where-Object { $_.hash -eq $currentRelease } | Select-Object -First 1
$archiveUrl = $response.base_url + "/" + $release.archive

Write-Host "Downloading $archiveUrl... (Will take a minute or two)"
$installDir = "C:\src"
if (-Not (Test-Path $installDir)) {
    New-Item -ItemType Directory -Force -Path $installDir | Out-Null
}
$zipPath = Join-Path $installDir "flutter.zip"
Invoke-WebRequest -Uri $archiveUrl -OutFile $zipPath -UseBasicParsing

Write-Host "Extracting using System.IO.Compression.ZipFile... This is fast!"
if (Test-Path "C:\src\flutter") { Remove-Item -Path "C:\src\flutter" -Recurse -Force }
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::ExtractToDirectory($zipPath, $installDir)

Write-Host "Cleaning up..."
Remove-Item $zipPath

Write-Host "Adding to PATH..."
$flutterBin = "C:\src\flutter\bin"
$path = [Environment]::GetEnvironmentVariable("Path", "User")
if ($path -notmatch [regex]::Escape($flutterBin)) {
    $newPath = $path + ";" + $flutterBin
    [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
}
Write-Host "Flutter installed correctly at $flutterBin"
