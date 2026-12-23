@echo off
setlocal

:: 1. Header & Options
echo ========================================================
echo                BULK LYRICS FETCHER (.LRC)
echo ========================================================
echo  Downloads synced (.lrc) lyrics from LRCLIB using
echo  embedded audio metadata or "Artist - Title" filenames
echo ========================================================
choice /c YN /n /m "Include subfolders? (Y/N): "
set "inc_sub=%errorlevel%"

echo.
choice /c YN /n /m "Overwrite existing .lrc files? (Y/N): "
set "overwrite=%errorlevel%"

:: 2. Open Folder Browser Dialog
for /f "usebackq delims=" %%I in (`powershell -NoProfile -Command "Add-Type -AssemblyName System.Windows.Forms; $f = New-Object System.Windows.Forms.FolderBrowserDialog; $f.Description = 'Select the music folder to fetch synced (.lrc) lyrics'; if($f.ShowDialog() -eq 'OK'){ $f.SelectedPath }"`) do set "target=%%I"

if not defined target (
    echo Folder selection canceled.
    pause
    exit /b
)

:: 3. Pass variables safely and fetch lyrics via PowerShell
set "PS_TARGET=%target%"
set "PS_SUB=%inc_sub%"
set "PS_OVER=%overwrite%"

powershell -NoProfile -Command ^
    "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12;" ^
    "$target = $env:PS_TARGET;" ^
    "$hostUrl = 'https://lrclib.net';" ^
    "$apiPath = '/api/search';" ^
    "$endpoint = $hostUrl + $apiPath;" ^
    "$exts = @('.mp3', '.flac', '.m4a', '.wav', '.ogg', '.opus');" ^
    "if ($env:PS_SUB -eq '1') {" ^
    "    $files = Get-ChildItem -LiteralPath $target -File -Recurse | Where-Object { $exts -contains $_.Extension.ToLower() }" ^
    "} else {" ^
    "    $files = Get-ChildItem -LiteralPath $target -File | Where-Object { $exts -contains $_.Extension.ToLower() }" ^
    "}" ^
    "if (-not $files) {" ^
    "    Write-Host 'No supported audio files found in the selected folder.' -ForegroundColor Yellow;" ^
    "    exit 1" ^
    "}" ^
    "$shell = New-Object -ComObject Shell.Application;" ^
    "$fetched = 0; $skipped = 0; $notFound = 0;" ^
    "$utf8NoBom = New-Object System.Text.UTF8Encoding($false);" ^
    "$headers = @{ 'User-Agent' = 'BulkYT2MP3-LyricsFetcher/1.0 (https://github.com)' };" ^
    "foreach ($f in $files) {" ^
    "    $lrcPath = Join-Path $f.DirectoryName ($f.BaseName + '.lrc');" ^
    "    if ((Test-Path -LiteralPath $lrcPath) -and ($env:PS_OVER -ne '1')) {" ^
    "        Write-Host ('[SKIP] Already exists: ' + $f.Name) -ForegroundColor DarkGray;" ^
    "        $skipped++; continue" ^
    "    }" ^
    "    $folderObj = $shell.Namespace($f.DirectoryName);" ^
    "    $itemObj = $folderObj.ParseName($f.Name);" ^
    "    $metaArtist = ($folderObj.GetDetailsOf($itemObj, 13)).Trim();" ^
    "    if (-not $metaArtist) { $metaArtist = ($folderObj.GetDetailsOf($itemObj, 20)).Trim() }" ^
    "    $metaTitle = ($folderObj.GetDetailsOf($itemObj, 21)).Trim();" ^
    "    $cleanName = $f.BaseName -replace '\s*[\(\[](official|audio|video|music video|lyric|lyrics|visualizer|hd|4k|remastered|live).*?[\)\]]', '';" ^
    "    $cleanName = $cleanName.Trim();" ^
    "    $artist = $metaArtist;" ^
    "    $title = if ($metaTitle) { $metaTitle } else { $cleanName };" ^
    "    if (-not $artist -and ($cleanName -match '^(.*?)\s+-\s+(.*)$')) {" ^
    "        $artist = $matches[1].Trim();" ^
    "        $title = $matches[2].Trim();" ^
    "    }" ^
    "    if ($artist -match ',') { $artist = ($artist -split ',')[0].Trim() }" ^
    "    $title = ($title -replace '\s*[\(\[](official|audio|video|music video|lyric|lyrics|visualizer|hd|4k|remastered|feat\..*?).*?[\)\]]', '').Trim();" ^
    "    $lyricsText = $null;" ^
    "    try {" ^
    "        if ($artist -and $title) {" ^
    "            $url1 = $endpoint + '?track_name=' + [uri]::EscapeDataString($title) + '&artist_name=' + [uri]::EscapeDataString($artist);" ^
    "            $res1 = Invoke-RestMethod -Uri $url1 -Headers $headers -TimeoutSec 15 -ErrorAction Stop;" ^
    "            $match1 = $res1 | Where-Object { $_.syncedLyrics } | Select-Object -First 1;" ^
    "            if (-not $match1) { $match1 = $res1 | Where-Object { $_.plainLyrics } | Select-Object -First 1 }" ^
    "            if ($match1) { $lyricsText = if ($match1.syncedLyrics) { $match1.syncedLyrics } else { $match1.plainLyrics } }" ^
    "        }" ^
    "        if (-not $lyricsText) {" ^
    "            $q = if ($artist) { $artist + ' ' + $title } else { $title };" ^
    "            $url2 = $endpoint + '?q=' + [uri]::EscapeDataString($q);" ^
    "            $res2 = Invoke-RestMethod -Uri $url2 -Headers $headers -TimeoutSec 15 -ErrorAction Stop;" ^
    "            $match2 = $res2 | Where-Object { $_.syncedLyrics } | Select-Object -First 1;" ^
    "            if (-not $match2) { $match2 = $res2 | Where-Object { $_.plainLyrics } | Select-Object -First 1 }" ^
    "            if ($match2) { $lyricsText = if ($match2.syncedLyrics) { $match2.syncedLyrics } else { $match2.plainLyrics } }" ^
    "        }" ^
    "    } catch { }" ^
    "    if ($lyricsText) {" ^
    "        [System.IO.File]::WriteAllText($lrcPath, $lyricsText, $utf8NoBom);" ^
    "        Write-Host ('[OK]   Saved lyrics:   ' + $f.BaseName + '.lrc') -ForegroundColor Green;" ^
    "        $fetched++" ^
    "    } else {" ^
    "        Write-Host ('[MISS] Not found:      ' + $f.Name + ' (' + $artist + ' - ' + $title + ')') -ForegroundColor Yellow;" ^
    "        $notFound++" ^
    "    }" ^
    "    Start-Sleep -Milliseconds 300" ^
    "}" ^
    "Write-Host '';" ^
    "Write-Host '========================================================';" ^
    "Write-Host ('Summary: ' + $fetched + ' downloaded | ' + $skipped + ' skipped | ' + $notFound + ' not found') -ForegroundColor Cyan;" ^
    "Write-Host '========================================================'"

echo.
pause
endlocal
