Но вот важный момент: и Vanessa Automation, и Vanessa ADD — это обычные epf-обработки, которые запускаются напрямую из командной строки платформы 1С, без OneScript вообще. vrunner — лишь удобная обёртка, которая сама формирует эту строку запуска. Её можно написать в PowerShell/bat руками — тогда OneScript не нужен вовсе, и задача «замены» решается правильнее, чем через Исполнитель.

Как запустить дымовые тесты без OneScript
Строка запуска Vanessa Automation в пакетном режиме: pr-mex.github.iohabr.com

text
1cv8c.exe /TestManager /Execute <путь к vanessa-automation-single.epf> /IBConnectionString <база> /C"StartFeaturePlayer;QuietInstallVanessaExt;VAParams=<файл настроек>"
Точно так же запускается и BDD-раннер Vanessa-ADD (bddRunner.epf) — файл настроек передаётся через VBParams, ключи StartFeaturePlayer и /TESTMANAGER подставляются в строку запуска вручную infostart.ru. Бонус: у самой Vanessa Automation есть встроенный генератор дымовых тестов (параметр GenerateSmokeTest), то есть дымовые сценарии можно не только гонять, но и генерировать без ADD. pr-mex.github.io

1. Скрипт установки setup.ps1 (без OneScript)
powershell
# ===== setup.ps1 — Vanessa Automation + ADD без OneScript =====
$ErrorActionPreference = "Stop"

$V8Bin       = "C:\Program Files\1cv8\8.3.24.1548\bin"   # путь к bin вашей платформы 1С
$ProjectRoot = "C:\1c-smoke-project"
$VaVersion   = "1.2.043.47"                              # релиз Vanessa Automation с GitHub

if (-not (Test-Path "$V8Bin\1cv8c.exe")) {
    throw "1cv8c.exe не найден в '$V8Bin'. Поправьте переменную V8Bin."
}

# --- Каркас проекта ---
$dirs = @("$ProjectRoot\tests\features", "$ProjectRoot\tools\JSON", "$ProjectRoot\tools\VA", "$ProjectRoot\build", "$ProjectRoot\base")
foreach ($d in $dirs) { New-Item -ItemType Directory -Force -Path $d | Out-Null }

# --- Скачиваем и распаковываем Vanessa Automation (single-версия одним epf) ---
# Имена файлов-ассетов сверьте на странице релиза: github.com/Pr-Mex/vanessa-automation/releases
$vaUrl = "https://github.com/Pr-Mex/vanessa-automation/releases/download/v$VaVersion/VanessaAutomationSingle.zip"
$vaZip = "$env:TEMP\va-single.zip"
Invoke-WebRequest -Uri $vaUrl -OutFile $vaZip
Expand-Archive -Path $vaZip -DestinationPath "$ProjectRoot\tools\VA" -Force
Write-Host "Vanessa Automation распакована в $($ProjectRoot)\tools\VA"

# --- (опционально) Vanessa-ADD для набора готовых дымовых тестов ---
# Скачайте релиз с github.com/vanessa-opensource/add/releases и распакуйте,
# например, в $ProjectRoot\tools\ADD — нужный файл: bddRunner.epf

# --- Тестовая база без конфигурации (создадим через конфигуратор bat-скриптом на шаге 2) ---
# --- Разрешаем запуск внешних обработок без диалога безопасности ---
$security = Join-Path $env:APPDATA "1C\1Cv8\conf\ext_int.cfg"
if (-not (Test-Path $security)) {
    "1CEV8ALL.{C:\\" | Set-Content -Path $security -Encoding UTF8
    Write-Host "Создан $security — при первом запуске при необходимости скорректируйте разрешения."
}

Write-Host "Готово. OneScript не требуется."
2. Создание тестовой базы init_base.bat (однократно)
bat
@echo off
set V8BIN=C:\Program Files\1cv8\8.3.24.1548\bin
set BASE=C:\1c-smoke-project\base

rem Создаём пустую базу и загружаем конфигурацию из dt (если нужна)
if not exist "%BASE%\1Cv8.1CD" (
    mkdir "%BASE%"
    "%V8BIN%\1cv8.exe" CREATEINFOBASE File="%BASE%;" /Out "%~dp0build\init-log.txt"
    rem при необходимости загрузить конфигурацию:
    rem "%V8BIN%\1cv8.exe" DESIGNER /F "%BASE%" /LoadCfg "C:\path\to\cfg\1cv8.cf" /UpdateDBCfg
)
3. Настройки тестов tools\JSON\VAParams.json
Имена настроек совпадают с полями формы VA; точное имя любого поля узнаёте, наведя курсор на элемент и нажав ALT+H. pr-mex.github.io

json
{
    "КаталогФич": "C:\\1c-smoke-project\\tests\\features",
    "СписокТеговОтбор": ["@Smoke"],
    "ОстановкаПриВозникновенииОшибки": false,
    "ДелатьОтчетВФорматеАллюр": true,
    "КаталогВыгрузкиAllure": "C:\\1c-smoke-project\\build\\allure-results",
    "ДанныеКлиентовТестирования": [
        {
            "Имя": "ТестовыйКлиент",
            "Синоним": "ТестовыйКлиент",
            "ПутьКИнфобазе": "File=\"C:\\1c-smoke-project\\base\";",
            "ПортЗапускаТестКлиента": 48010,
            "ДопПараметры": "",
            "ТипКлиента": "Тонкий",
            "ИмяКомпьютера": "localhost"
        }
    ]
}
4. Запуск дымовых тестов run_smoke.bat
bat
@echo off
setlocal
set V8BIN=C:\Program Files\1cv8\8.3.24.1548\bin
set PROJECT=C:\1c-smoke-project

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
Если хотите именно набор готовых дымовых тестов Vanessa-ADD, а не только свои фичи — тем же способом запускается bddRunner.epf из поставки ADD с файлом настроек в ключе VBParams: infostart.ru

bat
"%V8BIN%\1cv8c.exe" /TESTMANAGER /F "%PROJECT%\base" /N "Администратор" /P "" ^
    /Execute "<путь>\bddRunner.epf" ^
    /C"StartFeaturePlayer;workspaceRoot=%PROJECT%\tests;VBParams=%PROJECT%\tools\JSON\bddRunnerAutostartSettings.json"
Что теряете, отказавшись от vrunner — и что с этим делать
Лог в консоль в реальном времени. Платформа 1С не умеет писать в stdout/stderr, поэтому vrunner гоняет лог через временный файл infostart.ru. Без него следите за /Out va-out.txt и отчётами.
Код возврата для CI. Прямой запуск не вернёт статус тестов как код процесса. В CI парсьте отчёт Allure/JUnit или журнал /Out-файла; у VA есть отдельный механизм возврата статуса (раздел ReturnStatus в документации) pr-mex.github.io.
Удобства init-dev, автоопределение версии платформы — выполняются вашими скриптами, как в init_base.bat выше.
А если хочется всё-таки «на языке 1С» — проверяйте мир не 1С:Исполнителя, а скрипты PowerShell (как в GitLab CI у команды Самолёт: исполнителем пайплайна там выступает именно PowerShell, запускающий 1С с этой строкой) habr.com.
