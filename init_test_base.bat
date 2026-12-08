@echo off
set V8BIN=C:\Program Files\1cv8\8.3.27.1719\bin
set BASE=C:\luponos\1c-smoke-project

rem Создаём пустую базу и загружаем конфигурацию из dt (если нужна)
if not exist "%BASE%\1Cv8.1CD" (
    mkdir "%BASE%"
    "%V8BIN%\1cv8.exe" CREATEINFOBASE File="%BASE%;" /Out "%~dp0build\init-log.txt"
    rem при необходимости загрузить конфигурацию:
    rem "%V8BIN%\1cv8.exe" DESIGNER /F "%BASE%" /LoadCfg "C:\path\to\cfg\1cv8.cf" /UpdateDBCfg
)
