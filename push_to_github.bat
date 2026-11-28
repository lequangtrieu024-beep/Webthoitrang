@echo off
echo ========================================================
echo   Dang day source code Webthoitrang len GitHub...
echo ========================================================
git push -u origin main
if %ERRORLEVEL% equ 0 (
    echo.
    echo ========================================================
    echo   THANH CONG! Ma nguon da duoc day len GitHub:
    echo   https://github.com/lequangtrieu024-beep/Webthoitrang
    echo ========================================================
) else (
    echo.
    echo [Luu y] Neu gap loi "Repository not found":
    echo Hay tao repository trong tren GitHub tai: https://github.com/new
    echo voi ten "Webthoitrang", sau do chay lai file nay!
)
pause
