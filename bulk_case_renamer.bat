@echo off
setlocal

:: 1. Select case mode
echo ============================================
echo          BATCH FILE CASE RENAMER
echo ============================================
echo  [1] lowercase       (example file.txt)
echo  [2] UPPERCASE       (EXAMPLE FILE.TXT)
echo  [3] Sentence case   (Example file.txt)
echo  [4] Title Case      (Example File.txt)
echo ============================================
choice /c 1234 /n /m "Select mode (1-4): "
set "mode=%errorlevel%"

:: 2. Open Folder Browser Dialog
for /f "usebackq delims=" %%I in (`powershell -NoProfile -Command "Add-Type -AssemblyName System.Windows.Forms; $f = New-Object System.Windows.Forms.FolderBrowserDialog; $f.Description = 'Select the folder containing the files to rename'; if($f.ShowDialog() -eq 'OK'){ $f.SelectedPath }"`) do set "target=%%I"

if not defined target (
    echo Folder selection canceled.
    pause
    exit /b
)

:: 3. Pass variables safely via environment and rename files
set "PS_TARGET=%target%"
set "PS_SELF=%~f0"
set "PS_MODE=%mode%"

powershell -NoProfile -Command ^
    "$ti = (Get-Culture).TextInfo;" ^
    "Get-ChildItem -LiteralPath $env:PS_TARGET -File | Where-Object { $_.FullName -ne $env:PS_SELF } | ForEach-Object {" ^
    "    $base = $_.BaseName;" ^
    "    $ext = $_.Extension;" ^
    "    switch ($env:PS_MODE) {" ^
    "        '1' { $newName = $base.ToLower() + $ext.ToLower() }" ^
    "        '2' { $newName = $base.ToUpper() + $ext.ToUpper() }" ^
    "        '3' { $newName = if ($base.Length -gt 0) { $base.Substring(0,1).ToUpper() + $base.Substring(1).ToLower() + $ext.ToLower() } else { $ext.ToLower() } }" ^
    "        '4' { $newName = $ti.ToTitleCase($base.ToLower()) + $ext.ToLower() }" ^
    "    }" ^
    "    if ($newName -and ($_.Name -cne $newName)) {" ^
    "        Rename-Item -LiteralPath $_.FullName -NewName $newName" ^
    "    }" ^
    "}"

echo.
echo Done! All files in "%target%" have been renamed.
pause
endlocal
