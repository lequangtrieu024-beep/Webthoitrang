@echo off
set "CATALINA_HOME=C:\apache-tomcat-10.1.57-windows-x64\apache-tomcat-10.1.57"
set "CATALINA_BASE=C:\apache-tomcat-10.1.57-windows-x64\apache-tomcat-10.1.57"

echo ===================================================
echo [1/4] Dung Tomcat de tranh khoa file (file lock)...
call "%CATALINA_HOME%\bin\shutdown.bat" >nul 2>&1
timeout /t 2 /nobreak >nul

for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":8080" ^| findstr "LISTENING"') do (
    taskkill /f /pid %%a >nul 2>&1
)
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":8005" ^| findstr "LISTENING"') do (
    taskkill /f /pid %%a >nul 2>&1
)
timeout /t 2 /nobreak >nul

echo [2/4] Xoa thu muc deploy cu neu con...
if exist "%CATALINA_HOME%\webapps\ShopDuck" (
    rmdir /s /q "%CATALINA_HOME%\webapps\ShopDuck" >nul 2>&1
    timeout /t 1 /nobreak >nul
    if exist "%CATALINA_HOME%\webapps\ShopDuck" (
        rmdir /s /q "%CATALINA_HOME%\webapps\ShopDuck" >nul 2>&1
    )
)
if exist "%CATALINA_HOME%\webapps\ShopDuck.war" del /f /q "%CATALINA_HOME%\webapps\ShopDuck.war" >nul 2>&1

echo [3/4] Build file WAR bang Maven...
call mvn clean package
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Build Maven that bai!
    pause
    exit /b %ERRORLEVEL%
)

echo [4/4] Copy file WAR moi va thu muc ung dung vao webapps...
copy /y "target\ShopDuck.war" "%CATALINA_HOME%\webapps\ShopDuck.war" >nul
if exist "target\ShopDuck" (
    xcopy /e /i /y "target\ShopDuck" "%CATALINA_HOME%\webapps\ShopDuck" >nul
)

echo Khoi dong lai Tomcat...
set "CATALINA_HOME=C:\apache-tomcat-10.1.57-windows-x64\apache-tomcat-10.1.57"
set "CATALINA_BASE=C:\apache-tomcat-10.1.57-windows-x64\apache-tomcat-10.1.57"
call "%CATALINA_HOME%\bin\startup.bat"

echo.
echo ===================================================
echo  Thanh cong! Truy cap ung dung tai:
echo  http://localhost:8080/ShopDuck/
echo ===================================================

