@echo off
title Uninstall - YouTube Downloader Tools
echo Uninstalling yt-dlp, FFmpeg, and Deno...
echo.

winget uninstall -e --id yt-dlp.yt-dlp
winget uninstall -e --id Gyan.FFmpeg
winget uninstall -e --id DenoLand.Deno

echo.
echo Uninstall done.
pause
