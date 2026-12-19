@echo off
setlocal
cd /d "%~dp0"
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
set "IIS=%ProgramFiles%\IIS Express\iisexpress.exe"
if not exist "%IIS%" set "IIS=%ProgramFiles(x86)%\IIS Express\iisexpress.exe"
if not exist "%VSWHERE%" goto missing
if not exist "%IIS%" goto missing
set "BUILD="
for /f "usebackq delims=" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.Component.MSBuild -find MSBuild\**\Bin\MSBuild.exe`) do if not defined BUILD set "BUILD=%%i"
if not defined BUILD goto missing
"%BUILD%" "N9_QLCAFE.sln" /nologo /verbosity:minimal /p:Configuration=Debug
if errorlevel 1 goto failed
set "PORT=50984"
echo Mo http://localhost:%PORT%/Login.aspx - tai khoan admin / admin
echo Giu cua so nay trong luc thu. Nhan Q de dung IIS Express.
if not defined MOC_CAFE_NO_BROWSER start "" /b powershell.exe -NoProfile -Command "Start-Sleep -Seconds 2; Start-Process 'http://localhost:%PORT%/Login.aspx'"
"%IIS%" /path:"%CD%\N9_QLCAFE\N9_QLCAFE" /port:%PORT%
if errorlevel 1 goto failed
exit /b 0
:missing
echo Can Visual Studio voi ASP.NET and web development, IIS Express, .NET 4.7.2 va SQL Server Express 2017 tro len.
:failed
echo Xem muc Chay thu trong README.md. Ban cung co the mo N9_QLCAFE.sln va nhan F5.
pause
exit /b 1
