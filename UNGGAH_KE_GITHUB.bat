@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
title Unggah Mafaza GP ke GitHub
echo ================================================
echo   Mafaza GP - Generator Prompt Cerita Anak
echo   Unggah otomatis ke GitHub Pages
echo ================================================
echo.
where git >nul 2>nul
if errorlevel 1 goto nogit

set "GHUSER="
set /p GHUSER=Username GitHub Anda: 
if "%GHUSER%"=="" goto nouser
set "GHREPO=mafaza-generator-prompt"
set /p GHREPO=Nama repository [Enter = mafaza-generator-prompt]: 
echo.

echo [1/5] Mengisi alamat situs pada preview WhatsApp...
powershell -NoProfile -Command "$p=Join-Path (Get-Location) 'index.html'; $t=[IO.File]::ReadAllText($p); $t=$t.Replace('https://USERNAME.github.io/REPO/','https://%GHUSER%.github.io/%GHREPO%/'); [IO.File]::WriteAllText($p,$t,(New-Object Text.UTF8Encoding $false))"

echo [2/5] Menyiapkan Git...
if not exist ".git" git init >nul
git config user.email >nul 2>nul
if errorlevel 1 git config user.email "%GHUSER%@users.noreply.github.com"
git config user.name >nul 2>nul
if errorlevel 1 git config user.name "%GHUSER%"
git add -A
git commit -m "Unggah Mafaza GP" >nul 2>nul
git branch -M main
git remote remove origin >nul 2>nul
git remote add origin https://github.com/%GHUSER%/%GHREPO%.git

echo [3/5] Membuat repository di GitHub...
where gh >nul 2>nul
if errorlevel 1 goto manualrepo
gh auth status >nul 2>nul
if errorlevel 1 gh auth login
gh repo create %GHUSER%/%GHREPO% --public >nul 2>nul
goto push

:manualrepo
echo GitHub CLI tidak ditemukan. Buat repository kosong secara manual:
echo   Nama: %GHREPO%   Tipe: Public   (jangan centang README)
start https://github.com/new?name=%GHREPO%
echo Setelah repository dibuat, tekan tombol apa saja untuk lanjut.
pause >nul

:push
echo [4/5] Mengunggah file ke GitHub...
git push -u origin main --force
if errorlevel 1 goto pushfail

echo [5/5] Mengaktifkan GitHub Pages...
where gh >nul 2>nul
if errorlevel 1 goto manualpages
gh api -X POST repos/%GHUSER%/%GHREPO%/pages -f "source[branch]=main" -f "source[path]=/" >nul 2>nul
goto done

:manualpages
echo Aktifkan Pages: Settings - Pages - Source: Deploy from a branch - main - folder /root - Save.
start https://github.com/%GHUSER%/%GHREPO%/settings/pages

:done
echo.
echo ================================================
echo SELESAI. Alamat situs Anda ^(aktif dalam 1-3 menit^):
echo https://%GHUSER%.github.io/%GHREPO%/
echo ================================================
echo Jika preview WhatsApp belum berubah, kirim ulang tautan setelah beberapa menit.
timeout /t 5 >nul
start https://%GHUSER%.github.io/%GHREPO%/
pause
exit /b 0

:nogit
echo [GAGAL] Git belum terpasang. Pasang dulu, lalu jalankan ulang file ini.
start https://git-scm.com/download/win
pause
exit /b 1

:nouser
echo Username GitHub wajib diisi.
pause
exit /b 1

:pushfail
echo [GAGAL] Unggah ditolak. Pastikan sudah login GitHub dan repository sudah ada.
pause
exit /b 1
