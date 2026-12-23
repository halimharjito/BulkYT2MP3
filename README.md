# BulkYT2MP3 (Windows)

An all-in-one collection of Windows `.bat` scripts to download **YouTube** and **YouTube Music** playlists, albums, or single tracks as MP3 files with cover art, fetch synced `.lrc` lyrics, and organize your local music library using `yt-dlp`, `FFmpeg`, and PowerShell.

## Features
- **Central Launcher (`LAUNCHER.bat`)**: Interactive menu to access all downloader, organizer, lyrics, and maintenance tools in one place.
- **YouTube & YouTube Music Downloader (`bulkytmp3.bat`)**:
  - Supports both standard `youtube.com` and `https://youtube.com` URLs (playlists, albums, and single tracks).
  - Playlist/Album mode: saves into a dedicated folder per playlist with album and track number tags.
  - Single track/video mode: saves to a separate folder.
  - Highest MP3 quality (VBR 0), embedded cover art (square cover art preserved on YouTube Music links), and title/artist metadata.
  - Automatically skips already downloaded items on re-runs.
- **Bulk Album Metadata Updater (`bulk_album_updater.bat`)**: Batch-update the `Album` tag across `.mp3`, `.flac`, `.m4a`, and `.wav` files via a native folder browser dialog.
- **Bulk File Case Renamer (`bulk_case_renamer.bat`)**: Rename filenames in a folder to `lowercase`, `UPPERCASE`, `Sentence case`, or `Title Case`.
- **Bulk Playlist Generator (`bulk_playlist_generator.bat`)**: Generate portable UTF-8 `.m3u8` playlists with custom sorting (A–Z, newest/oldest, shuffle) and optional subfolder scanning.
- **Bulk Lyrics Fetcher (`lyrics_finder.bat`) *(BETA)***: Download synced (`.lrc`) lyrics—with plain lyrics fallback—from LRCLIB using embedded audio metadata or `Artist - Title` filenames, with optional subfolder recursion and overwrite control.

## Included Scripts

| Script | Description |
| :--- | :--- |
| `LAUNCHER.bat` | Main interactive hub to run any tool or update `yt-dlp` |
| `bulkytmp3.bat` | Download YouTube & YouTube Music playlists, albums, or single tracks as MP3 |
| `bulk_album_updater.bat` | Batch-update album metadata tags for audio files |
| `bulk_case_renamer.bat` | Batch-rename file capitalization (`lowercase`, `UPPERCASE`, `Sentence case`, `Title Case`) |
| `bulk_playlist_generator.bat` | Generate `.m3u8` playlists from any music folder |
| `lyrics_finder.bat` | Fetch and save synced (`.lrc`) lyrics from LRCLIB (BETA) |
| `install_dependencies.bat` | One-time setup script to install `yt-dlp`, `FFmpeg`, and `Deno` via `winget` |
| `uninstall.bat` | Remove installed dependencies |

## Setup (One-Time)
1. Download this repository (click the green **Code** button, then **Download ZIP**) and extract it.
2. Double-click `install_dependencies.bat` (or select option **[7]** inside `LAUNCHER.bat`). It installs `yt-dlp`, `FFmpeg`, and `Deno` using `winget` (built into Windows 10/11).
3. Close the window once installation finishes.

Manual alternative: open Command Prompt and run:
```bat
winget install yt-dlp.yt-dlp Gyan.FFmpeg DenoLand.Deno
```

## Usage
1. Double-click **`LAUNCHER.bat`**.
2. Press the corresponding number key (`0`–`8`) for the tool you want to use:
   - Press **`1`** to download YouTube / YouTube Music playlists (**P**) or single tracks (**S**).
   - Press **`2`**–**`5`** to organize metadata, rename files, generate `.m3u8` playlists, or fetch `.lrc` lyrics using the folder picker dialog.
   - Press **`6`** to quickly update `yt-dlp` if downloads fail.
   - Press **`7`**–**`8`** to install or uninstall dependencies.

Default download locations:
- **Playlists / Albums**: `Music\YouTube Playlists\<playlist name>\`
- **Singles**: `Music\YouTube Singles\`
- **Lyrics (`.lrc`)**: Saved next to each audio file in the selected folder (`<filename>.lrc`, UTF-8 without BOM).

## Troubleshooting
- **"yt-dlp not found"**: Close all CMD windows and reopen `LAUNCHER.bat`, or restart your PC.
- **Download or HTTP 403 errors**: Open `LAUNCHER.bat` and press **`6`** to update `yt-dlp`, or run `winget upgrade yt-dlp.yt-dlp`.
- **Install timeout (504)**: GitHub/winget servers were busy; run `install_dependencies.bat` again.
- **Lyrics not found (`[MISS]`)**: Check that your audio files have artist/title tags or follow the `Artist - Title` naming format; `lyrics_finder.bat` supports `.mp3`, `.flac`, `.m4a`, `.wav`, `.ogg`, and `.opus`.

## Disclaimer
For personal use only. Download only content you own or have permission to download, and respect YouTube's Terms of Service and copyright law. This project is not affiliated with YouTube, yt-dlp, FFmpeg, or LRCLIB.

## License
MIT
