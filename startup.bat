@echo off
setlocal
set "CATALINA_HOME=C:\apache-tomcat-10.1.57-windows-x64\apache-tomcat-10.1.57"
set "CATALINA_BASE=C:\apache-tomcat-10.1.57-windows-x64\apache-tomcat-10.1.57"

echo ===================================================
echo [ShopDuck] Dang build va khoi dong may chu Tomcat...
echo ===================================================

if exist "%~dp0shopduck\deploy.bat" (
    cd /d "%~dp0shopduck"
    call deploy.bat
) else (
    call "%CATALINA_HOME%\bin\startup.bat"
)
