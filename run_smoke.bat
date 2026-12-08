@echo off
setlocal
set V8BIN=C:\Program Files\1cv8\8.3.27.1719\bin
set PROJECT=C:\luponos\1c-smoke-project

"%V8BIN%\1cv8c.exe" /N"" /TestManager ^
    /DisableStartupDialogs /DisableStartupMessages ^
    /Out "%PROJECT%\build\va-out.txt" ^
    /Execute "%PROJECT%\tools\VA\vanessa-automation-single.epf" ^
    /IBConnectionString "File=""%PROJECT%\base"";" ^
    /C"StartFeaturePlayer;QuietInstallVanessaExt;VAParams=%PROJECT%\tools\JSON\VAParams.json"

echo.
echo Лог сеанса:       %PROJECT%\build\va-out.txt
echo Отчёт Allure:     %PROJECT%\build\allure-results
endlocal
