@echo off
title Uninstall - YouTube Downloader Tools
echo Uninstalling yt-dlp, FFmpeg, and Deno...
echo.

winget uninstall -e --id yt-dlp.yt-dlp --force
winget uninstall -e --id Gyan.FFmpeg --force
winget uninstall -e --id DenoLand.Deno --force

echo.
echo Uninstall done.
pause

