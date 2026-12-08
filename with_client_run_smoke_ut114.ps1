# run_smoke_ut_ec.ps1
$V8BIN   = "C:\Program Files\1cv8\8.3.27.1719\bin\1cv8c.exe"
$PROJECT = "C:\1c-\tests\ut114"
$VANESSA = "C:\1c-smoke-project"

& $V8BIN /TESTMANAGER /N'autoTest' /P'' `
    /IBConnectionString 'Srvr="srv:port";Ref="dev_itc5";' `
    /DisableStartupDialogs /DisableStartupMessages `
    /Out "$PROJECT\va-out.txt" `
    /Execute "$VANESSA\tools\VA\vanessa-automation-single.epf" `
    /C"StartFeaturePlayer;QuietInstallVanessaExt;VAParams=$VANESSA\tools\JSON\VAParams.json"

& %V8BIN% /TESTCLIENT /IBConnectionString 'Srvr="srv:port";Ref="dev_itc5";' /N'' /P'' /PORT 48001

Write-Host ""
Write-Host "��� ������:    $PROJECT\va-out.txt"
Write-Host "����� Allure:  $PROJECT\allure-results"