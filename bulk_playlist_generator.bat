@echo off
setlocal

:: 1. Select sorting mode
echo ============================================
echo          BULK PLAYLIST GENERATOR
echo ============================================
echo  [1] Sort by Name (A-Z)
echo  [2] Sort by Date Modified (Newest first)
echo  [3] Sort by Date Modified (Oldest first)
echo  [4] Shuffle (Random order)
echo ============================================
choice /c 1234 /n /m "Select track order (1-4): "
set "sort_mode=%errorlevel%"

:: 2. Include subfolders option
echo.
choice /c YN /n /m "Include subfolders? (Y/N): "
set "inc_sub=%errorlevel%"

:: 3. Open Folder Browser Dialog
for /f "usebackq delims=" %%I in (`powershell -NoProfile -Command "Add-Type -AssemblyName System.Windows.Forms; $f = New-Object System.Windows.Forms.FolderBrowserDialog; $f.Description = 'Select the music folder to generate a playlist (.m3u8)'; if($f.ShowDialog() -eq 'OK'){ $f.SelectedPath }"`) do set "target=%%I"

if not defined target (
    echo Folder selection canceled.
    pause
    exit /b
)

:: 4. Prompt for playlist filename (defaults to folder name)
for %%F in ("%target%") do set "default_name=%%~nxF"
echo.
set "pl_name="
set /p "pl_name=Enter playlist name (Press Enter for '%default_name%'): "
if not defined pl_name set "pl_name=%default_name%"

:: 5. Pass variables safely and generate .m3u8 playlist
set "PS_TARGET=%target%"
set "PS_SORT=%sort_mode%"
set "PS_SUB=%inc_sub%"
set "PS_NAME=%pl_name%"

powershell -NoProfile -Command ^
    "$target = $env:PS_TARGET;" ^
    "$exts = @('.mp3', '.flac', '.m4a', '.wav', '.ogg', '.aac', '.wma', '.opus');" ^
    "if ($env:PS_SUB -eq '1') {" ^
    "    $files = Get-ChildItem -LiteralPath $target -File -Recurse | Where-Object { $exts -contains $_.Extension.ToLower() }" ^
    "} else {" ^
    "    $files = Get-ChildItem -LiteralPath $target -File | Where-Object { $exts -contains $_.Extension.ToLower() }" ^
    "}" ^
    "if (-not $files) {" ^
    "    Write-Host 'No supported audio files found in the selected folder.' -ForegroundColor Yellow;" ^
    "    exit 1" ^
    "}" ^
    "switch ($env:PS_SORT) {" ^
    "    '1' { $files = $files | Sort-Object Name }" ^
    "    '2' { $files = $files | Sort-Object LastWriteTime -Descending }" ^
    "    '3' { $files = $files | Sort-Object LastWriteTime }" ^
    "    '4' { $files = $files | Get-Random -Count $files.Count }" ^
    "}" ^
    "$invalid = [System.IO.Path]::GetInvalidFileNameChars();" ^
    "$safeName = ($env:PS_NAME.ToCharArray() | ForEach-Object { if ($invalid -contains $_) { '_' } else { $_ } }) -join '';" ^
    "$safeName = $safeName.Trim();" ^
    "if (-not $safeName) { $safeName = 'Playlist' };" ^
    "$outFile = Join-Path $target ($safeName + '.m3u8');" ^
    "$lines = New-Object System.Collections.Generic.List[string];" ^
    "$lines.Add('#EXTM3U');" ^
    "foreach ($f in $files) {" ^
    "    $relPath = $f.FullName.Substring($target.Length).TrimStart('\');" ^
    "    $lines.Add('#EXTINF:-1,' + $f.BaseName);" ^
    "    $lines.Add($relPath);" ^
    "}" ^
    "$utf8NoBom = New-Object System.Text.UTF8Encoding($false);" ^
    "[System.IO.File]::WriteAllLines($outFile, $lines, $utf8NoBom);" ^
    "Write-Host ('Success! Created playlist with ' + $files.Count + ' tracks.') -ForegroundColor Green;" ^
    "Write-Host ('Saved to: ' + $outFile) -ForegroundColor Cyan"

echo.
pause
endlocal
