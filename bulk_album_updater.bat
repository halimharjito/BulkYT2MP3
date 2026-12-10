@echo off
setlocal enabledelayedexpansion
title Batch Music Album Metadata Updater

echo Opening folder selection dialog...

:: Launch Windows native FolderBrowserDialog via PowerShell
for /f "usebackq delims=" %%I in (`powershell -noprofile -command "Add-Type -AssemblyName System.Windows.Forms; $f = New-Object System.Windows.Forms.FolderBrowserDialog; $f.Description = 'Select Music Folder'; if($f.ShowDialog() -eq 'OK'){Write-Output $f.SelectedPath}"`) do set "target_folder=%%I"

:: Exit if the user cancels the folder selection
if "%target_folder%"=="" (
    echo Folder selection canceled. Exiting...
    pause
    exit /b
)

echo Selected folder: "%target_folder%"
echo.
set /p "new_album=Enter New Album Name: "

:: Validate input to prevent accidental blank metadata
if "%new_album%"=="" (
    echo Error: Album name cannot be empty. Exiting...
    pause
    exit /b
)

echo.
echo Updating metadata...

:: Navigate to the selected directory
pushd "%target_folder%"

set "count=0"
for %%f in (*.mp3 *.flac *.m4a *.wav) do (
    ffmpeg -y -v quiet -i "%%f" -c copy -metadata album="%new_album%" "temp_%%f"
    move /y "temp_%%f" "%%f" >nul
    echo [OK] Updated: %%f
    set /a count+=1
)

:: Return to the original directory
popd

echo.
if %count%==0 (
    echo No supported audio files (.mp3, .flac, .m4a, .wav) found in the selected folder.
) else (
    echo Done! Successfully updated %count% file(s).
)
pause