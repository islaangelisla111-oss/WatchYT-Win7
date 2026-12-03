@echo off
setlocal EnableDelayedExpansion

:: Auto-detect VLC (64-bit or 32-bit)
set "VLC_PATH=C:\Program Files\VideoLAN\VLC\vlc.exe"
if not exist "%VLC_PATH%" set "VLC_PATH=C:\Program Files (x86)\VideoLAN\VLC\vlc.exe"

:: Look for yt-dlp.exe and qjs.exe in the same folder as this .bat first, then fallback to VLC/Windows folders
set "YTDLP_PATH=%~dp0yt-dlp.exe"
if not exist "%YTDLP_PATH%" set "YTDLP_PATH=C:\Program Files\VideoLAN\VLC\yt-dlp.exe"

set "QJS_PATH=%~dp0qjs.exe"
if not exist "%QJS_PATH%" set "QJS_PATH=C:\Windows\qjs.exe"

set /p link="Paste YouTube link or Video ID: "
del "%TEMP%\yt_urls.txt" 2>nul
"%YTDLP_PATH%" --no-playlist --js-runtimes quickjs:"%QJS_PATH%" -g -f "bv*[height<=720]+ba/b[height<=720]" -- "!link!" > "%TEMP%\yt_urls.txt"

set "vid="
set "aud="
for /f "usebackq delims=" %%i in ("%TEMP%\yt_urls.txt") do (
    if not defined vid (set "vid=%%i") else (set "aud=%%i")
)
if not defined vid (
    echo ERROR: No stream link found.
    pause
    exit /b
)
> "%TEMP%\yt_stream.m3u" (
    echo #EXTM3U
    echo !vid!
)
if defined aud (
    start "" "%VLC_PATH%" "%TEMP%\yt_stream.m3u" --input-slave="!aud!"
) else (
    start "" "%VLC_PATH%" "%TEMP%\yt_stream.m3u"
)
