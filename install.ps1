
# ===== setup.ps1 — Vanessa Automation + ADD без OneScript =====
$ErrorActionPreference = "Stop"

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$V8Bin       = "C:\Program Files\1cv8\8.3.27.1719\bin"   # путь к bin вашей платформы 1С
$ProjectRoot = "C:\luponos\1c-smoke-project"
$Headers     = @{ "User-Agent" = "va-install-ps1" }       # GitHub API требует User-Agent

if (-not (Test-Path "$V8Bin\1cv8c.exe")) {
    throw "1cv8c.exe не найден в '$V8Bin'. Поправьте переменную V8Bin."
}

# --- Каркас проекта ---
$dirs = @("$ProjectRoot\tests\features", "$ProjectRoot\tools\JSON", "$ProjectRoot\tools\VA", "$ProjectRoot\build", "$ProjectRoot\base")
foreach ($d in $dirs) { New-Item -ItemType Directory -Force -Path $d | Out-Null }

# --- Получаем последний релиз Vanessa Automation через GitHub API ---
$api = "https://api.github.com/repos/Pr-Mex/vanessa-automation/releases/latest"
$release = Invoke-RestMethod -Uri $api -Headers $Headers
$tag = $release.tag_name
Write-Host "Последний релиз Vanessa Automation: $tag"

# --- Ищем среди ассетов релиза single-сборку (.epf или .zip) ---
$asset = $release.assets | Where-Object { $_.name -match "single" } | Select-Object -First 1
if (-not $asset) {
    throw "Single-сборка не найдена в ассетах релиза $tag. Скачайте вручную: https://github.com/Pr-Mex/vanessa-automation/releases/tag/$tag"
}

# --- Скачиваем и распаковываем/копируем в tools\VA ---
$dest = "$env:TEMP\$($asset.name)"
Write-Host "Скачиваю $($asset.name)..."
Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $dest -Headers $Headers -UseBasicParsing

if ($asset.name -like "*.zip") {
    Expand-Archive -Path $dest -DestinationPath "$ProjectRoot\tools\VA" -Force
} else {
    Copy-Item $dest "$ProjectRoot\tools\VA\$($asset.name)" -Force
}

Write-Host "Vanessa Automation готова в: $ProjectRoot\tools\VA"
Get-ChildItem "$ProjectRoot\tools\VA" | Select-Object -ExpandProperty Name

# --- (опционально) Vanessa-ADD для набора готовых дымовых тестов ---
# Скачайте релиз с github.com/vanessa-opensource/add/releases и распакуйте,
# например, в $ProjectRoot\tools\ADD — нужный файл: bddRunner.epf

# --- Тестовая база без конфигурации (создаётся отдельным bat-скриптом) ---

#s --- Разрешаем запуск внешних обработок без диалога безопасности ---
# Правильный механизм: параметр DisableUnsafeActionProtection в conf.cfg
$confDir  = Join-Path $env:APPDATA "1C\1Cv8\conf"
$confFile = Join-Path $confDir "conf.cfg"
New-Item -ItemType Directory -Force -Path $confDir | Out-Null

if (Test-Path $confFile) {
    $confContent = Get-Content $confFile -Raw
    if ($confContent -notmatch "DisableUnsafeActionProtection") {
        # маска только для тестового проекта; для всех баз — замените на ".*"
        Add-Content -Path $confFile -Value 'DisableUnsafeActionProtection=File="C:\\luponos\\1c-smoke-project.*;' -Encoding UTF8
        Write-Host "В $confFile добавлен DisableUnsafeActionProtection."
    } else {
        Write-Host "$confFile уже содержит DisableUnsafeActionProtection — не трогаю."
    }
} else {
    'DisableUnsafeActionProtection=File="C:\\luponos\\1c-smoke-project.*;' | Set-Content -Path $confFile -Encoding UTF8
    Write-Host "Создан $confFile."
}


Write-Host "Готово. OneScript не требуется."