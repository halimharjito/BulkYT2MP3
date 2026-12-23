@echo off
setlocal
title BulkYT2MP3 - All-in-One Music Utility Launcher

:MAIN_MENU
cls

:: Check dependencies availability in PATH
set "YTDLP_STATUS=MISSING"
set "FFMPEG_STATUS=MISSING"
set "DENO_STATUS=MISSING"
set "MISSING_COUNT=0"

where yt-dlp >nul 2>&1
if %errorlevel%==0 (set "YTDLP_STATUS=OK") else (set /a MISSING_COUNT+=1)

where ffmpeg >nul 2>&1
if %errorlevel%==0 (set "FFMPEG_STATUS=OK") else (set /a MISSING_COUNT+=1)

where deno >nul 2>&1
if %errorlevel%==0 (set "DENO_STATUS=OK") else (set /a MISSING_COUNT+=1)

echo ========================================================
echo               BULKYT2MP3 - MAIN LAUNCHER
echo ========================================================
echo  Status: yt-dlp [%YTDLP_STATUS%] ^| FFmpeg [%FFMPEG_STATUS%] ^| Deno [%DENO_STATUS%]
if %MISSING_COUNT% gtr 0 (
    echo  [!] Missing dependencies detected. Run [6] Setup first!
)
echo ========================================================
echo  [1] Download YouTube to MP3    (bulkytmp3.bat)
echo  [2] Update Album Metadata      (bulk_album_updater.bat)
echo  [3] Rename File Case           (bulk_case_renamer.bat)
echo  [4] Generate Playlist (.m3u8)  (bulk_playlist_generator.bat)
echo  [5] Find and save the lyrics   (lyrics_finder.bat) (BETA)
echo --------------------------------------------------------
echo  [6] Update yt-dlp              (Fix download errors)
echo  [7] Install Dependencies       (install_dependencies.bat)
echo  [8] Uninstall Tools            (uninstall.bat)
echo  [0] Exit
echo ========================================================
choice /c 123456780 /n /m "Select an option (0-8): "

if errorlevel 9 exit /b
if errorlevel 8 goto RUN_UNINSTALL
if errorlevel 7 goto RUN_SETUP
if errorlevel 6 goto UPDATE_YTDLP
if errorlevel 5 goto RUN_LYRICS
if errorlevel 4 goto RUN_PLAYLIST
if errorlevel 3 goto RUN_RENAMER
if errorlevel 2 goto RUN_ALBUM
if errorlevel 1 goto RUN_DOWNLOAD

:RUN_DOWNLOAD
call :LAUNCH_SCRIPT "bulkytmp3.bat"
goto MAIN_MENU

:RUN_ALBUM
call :LAUNCH_SCRIPT "bulk_album_updater.bat"
goto MAIN_MENU

:RUN_RENAMER
call :LAUNCH_SCRIPT "bulk_case_renamer.bat"
goto MAIN_MENU

:RUN_PLAYLIST
call :LAUNCH_SCRIPT "bulk_playlist_generator.bat"
goto MAIN_MENU

:RUN_LYRICS
call :LAUNCH_SCRIPT "lyrics_finder.bat"
goto MAIN_MENU

:UPDATE_YTDLP
cls
echo ========================================================
echo                   UPDATING YT-DLP...
echo ========================================================
if "%YTDLP_STATUS%"=="MISSING" (
    echo [ERROR] yt-dlp is not installed or not found in PATH.
    echo Please run Install Dependencies [6] first.
) else (
    yt-dlp -U
)
echo.
pause
goto MAIN_MENU

:RUN_SETUP
call :LAUNCH_SCRIPT "install_dependencies.bat"
goto MAIN_MENU

:RUN_UNINSTALL
call :LAUNCH_SCRIPT "uninstall.bat"
goto MAIN_MENU

:: Helper subroutine to safely call other scripts
:LAUNCH_SCRIPT
set "script_path=%~dp0%~1"
if exist "%script_path%" (
    cls
    call "%script_path%"
    cd /d "%~dp0"
) else (
    echo.
    echo [ERROR] "%~1" was not found in the current folder!
    echo Make sure all scripts are placed in the same directory.
    echo.
    pause
)
exit /b
