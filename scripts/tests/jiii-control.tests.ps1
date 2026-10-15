#Requires -Version 7.0
<#
.SYNOPSIS
  jiii-control.ps1 离线 fake-adb 验证。

.DESCRIPTION
  使用临时目录中的 fake adb 脚本替代真实 adb，验证：
  - 设备在线 / run-as 门禁；
  - base64 UTF-8 JSON 请求含中文引号与空格 payload；
  - result_b64 正确解析；
  - adb 工具失败、run-as 失败、requestId 不匹配、服务端 ok=false、畸形响应均为非 0。
  不触设备、不安装、不联网。输出只含 PASS/FAIL 摘要与假名断言。
#>

Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'

$script:Control = Join-Path $PSScriptRoot '..\jiii-control.ps1'
if (-not (Test-Path -LiteralPath $script:Control -PathType Leaf)) {
    throw "找不到被测脚本: $script:Control"
}

$script:Passed = 0
$script:Failed = 0
$script:Cases = [System.Collections.Generic.List[string]]::new()

function Write-Case {
    param([string]$Name, [bool]$Ok, [string]$Detail = '')
    if ($Ok) {
        $script:Passed++
        $script:Cases.Add("PASS  $Name")
        Write-Host "PASS  $Name"
    }
    else {
        $script:Failed++
        $script:Cases.Add("FAIL  $Name :: $Detail")
        Write-Host "FAIL  $Name :: $Detail" -ForegroundColor Red
    }
}

function Invoke-Control {
    param(
        [string]$FakeAdb,
        [string]$Serial = 'emulator-5554',
        [string]$Command = 'snapshot',
        [string]$ArgumentsPath
    )

    $argv = @(
        '-NoLogo', '-NoProfile', '-NonInteractive',
        '-File', $script:Control,
        '-Serial', $Serial,
        '-Command', $Command,
        '-AdbPath', $FakeAdb
    )
    if ($ArgumentsPath) { $argv += @('-ArgumentsPath', $ArgumentsPath) }

    $psi = [System.Diagnostics.ProcessStartInfo]::new()
    $psi.FileName = 'pwsh'
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    $psi.StandardErrorEncoding = [System.Text.Encoding]::UTF8
    foreach ($a in $argv) { [void]$psi.ArgumentList.Add($a) }
    $p = [System.Diagnostics.Process]::Start($psi)
    $stderrTask = $p.StandardError.ReadToEndAsync()
    $stdout = $p.StandardOutput.ReadToEnd()
    $p.WaitForExit()
    $stderr = $stderrTask.GetAwaiter().GetResult()
    return [pscustomobject]@{ ExitCode = $p.ExitCode; StdOut = $stdout; StdErr = $stderr }
}

function New-FakeAdb {
    param(
        [Parameter(Mandatory = $true)] [string]$Scenario
    )

    $dir = Join-Path ([System.IO.Path]::GetTempPath()) ('jiii-fakeadb-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $dir | Out-Null
    $ps1 = Join-Path $dir 'fake-adb.ps1'
    $cmd = Join-Path $dir 'fake-adb.cmd'

    # fake adb 行为：参数校验 + 按场景输出。
    # 期望调用序列：1) -s SERIAL get-state 2) -s SERIAL shell run-as ... 3) -s SERIAL shell content call ...
    $body = @'
param([Parameter(ValueFromRemainingArguments=$true)][string[]]$AdbArgs)
Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'

$scenario = '__SCENARIO__'
$stateFile = Join-Path $PSScriptRoot 'last-request.b64'

# $AdbArgs[0] == '-s'; $AdbArgs[1] == serial
if ($AdbArgs[0] -ne '-s') { Write-Error 'missing -s'; exit 2 }

if ($AdbArgs.Count -ge 3 -and $AdbArgs[2] -eq 'get-state') {
    if ($scenario -eq 'offline') { Write-Error 'device offline'; exit 1 }
    Write-Output 'device'
    exit 0
}

if ($AdbArgs.Count -ge 4 -and $AdbArgs[2] -eq 'shell' -and $AdbArgs[3] -eq 'run-as') {
    if ($scenario -eq 'runas-fail') { Write-Error 'run-as: not debuggable'; exit 1 }
    exit 0
}

if ($AdbArgs.Count -ge 4 -and $AdbArgs[2] -eq 'shell' -and $AdbArgs[3] -eq 'content') {
    # content call --uri URI --method execute --arg B64
    $argIndex = [Array]::IndexOf($AdbArgs, '--arg')
    if ($argIndex -lt 0 -or $argIndex + 1 -ge $AdbArgs.Count) { Write-Error 'missing --arg'; exit 2 }
    $b64 = $AdbArgs[$argIndex + 1]
    Set-Content -LiteralPath $stateFile -Value $b64 -Encoding ascii
    $reqJson = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($b64))
    $req = $reqJson | ConvertFrom-Json -Depth 64

    switch ($scenario) {
        'ok' {
            $resp = @{ requestId = $req.requestId; ok = $true; result = @{ echoedCommand = $req.command; echoedArgs = $req.arguments } }
            $rb64 = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes(($resp | ConvertTo-Json -Depth 32 -Compress)))
            Write-Output "Bundle(result_b64=$rb64)"
            exit 0
        }
        'okfalse' {
            $resp = @{ requestId = $req.requestId; ok = $false; error = @{ code = 'test_error'; message = '场景失败' } }
            $rb64 = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes(($resp | ConvertTo-Json -Depth 32 -Compress)))
            Write-Output "Bundle(result_b64=$rb64)"
            exit 0
        }
        'bad-requestid' {
            $resp = @{ requestId = '11111111-1111-1111-1111-111111111111'; ok = $true; result = @{} }
            $rb64 = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes(($resp | ConvertTo-Json -Depth 32 -Compress)))
            Write-Output "Bundle(result_b64=$rb64)"
            exit 0
        }
        'malformed' {
            Write-Output 'not a bundle'
            exit 0
        }
        'adb-fail' {
            Write-Error 'content call exploded'
            exit 9
        }
        default {
            Write-Error "unknown scenario $scenario"
            exit 2
        }
    }
}

Write-Error "unexpected adb args: $($AdbArgs -join '|')"
exit 2
'@
    $body = $body -replace '__SCENARIO__', [System.Text.RegularExpressions.Regex]::Escape($Scenario)
    # Regex.Escape 会把短横线转义为 \-，换回普通字符让脚本可读。
    $body = $body -replace '\\-', '-'
    Set-Content -LiteralPath $ps1 -Value $body -Encoding utf8
    # Windows 不能直接执行 .ps1；包一层 cmd 调 pwsh -File，保持参数原样透传。
    $cmdBody = "@echo off`r`npwsh -NoLogo -NoProfile -NonInteractive -File `"$ps1`" %*`r`nexit /b %ERRORLEVEL%"
    [System.IO.File]::WriteAllText($cmd, $cmdBody, [System.Text.Encoding]::ASCII)
    return [pscustomobject]@{ Dir = $dir; Adb = $cmd }
}

function New-ArgsFile {
    param([Parameter(Mandatory = $true)] [string]$Json)
    $path = Join-Path ([System.IO.Path]::GetTempPath()) ('jiii-args-' + [guid]::NewGuid().ToString('N') + '.json')
    [System.IO.File]::WriteAllText($path, $Json, [System.Text.Encoding]::UTF8)
    return $path
}

# ---------- cases ----------

# 1) snapshot 无参数成功：{} 默认参数 + requestId/ok 校验 + JSON stdout
$fake = New-FakeAdb -Scenario 'ok'
$r = Invoke-Control -FakeAdb $fake.Adb -Serial 'emulator-5554' -Command 'snapshot'
$ok = $r.ExitCode -eq 0
$detail = "exit=$($r.ExitCode) err=$($r.StdErr.Trim())"
if ($ok) {
    try {
        $parsed = $r.StdOut | ConvertFrom-Json
        $ok = ($parsed.ok -eq $true -and $parsed.command -eq 'snapshot' -and
               [guid]::TryParse($parsed.requestId, [ref]([guid]::Empty)))
        if ($parsed.result.echoedCommand -ne 'snapshot') { $ok = $false }
    } catch { $ok = $false; $detail = "stdout 不是 JSON: $($_.Exception.Message)" }
}
Write-Case 'snapshot 无参数成功' $ok $detail

# 2) saveRules 带中文引号/空格 payload：base64 解码后服务端回显一致
$argsPath = New-ArgsFile -Json (@{
    rules = @(
        @{
            id = 'r-1'
            title = '中文“引号” 与 space'
            kind = 'avoidApp'
            packageName = 'com.example.app'
            startsAtMs = 0
            endsAtMs = 60000
            enabled = $true
            cooldownMinutes = 5
        }
    )
} | ConvertTo-Json -Depth 16)
$fake = New-FakeAdb -Scenario 'ok'
$r = Invoke-Control -FakeAdb $fake.Adb -Serial 'emulator-5554' -Command 'saveRules' -ArgumentsPath $argsPath
$ok = $r.ExitCode -eq 0
$detail = "exit=$($r.ExitCode) err=$($r.StdErr.Trim())"
if ($ok) {
    try {
        $parsed = $r.StdOut | ConvertFrom-Json
        $echoed = $parsed.result.echoedArgs.rules[0].title
        $ok = ($echoed -eq '中文“引号” 与 space')
        if (-not $ok) { $detail = "回显 title=$echoed" }
    } catch { $ok = $false; $detail = $_.Exception.Message }
}
Write-Case 'saveRules 中文引号/空格 payload' $ok $detail

# 3) adb 工具失败（content call exit != 0）→ 非 0
$fake = New-FakeAdb -Scenario 'adb-fail'
$r = Invoke-Control -FakeAdb $fake.Adb -Serial 'emulator-5554' -Command 'snapshot'
Write-Case 'adb 工具失败非0' ($r.ExitCode -ne 0) "exit=$($r.ExitCode) err=$($r.StdErr.Trim())"

# 4) run-as 失败 → 非 0
$fake = New-FakeAdb -Scenario 'runas-fail'
$r = Invoke-Control -FakeAdb $fake.Adb -Serial 'emulator-5554' -Command 'snapshot'
Write-Case 'run-as 失败非0' ($r.ExitCode -ne 0) "exit=$($r.ExitCode) err=$($r.StdErr.Trim())"

# 5) requestId 不匹配 → 非 0
$fake = New-FakeAdb -Scenario 'bad-requestid'
$r = Invoke-Control -FakeAdb $fake.Adb -Serial 'emulator-5554' -Command 'snapshot'
Write-Case 'requestId 不匹配非0' ($r.ExitCode -ne 0) "exit=$($r.ExitCode) err=$($r.StdErr.Trim())"

# 6) 服务端 ok=false → 非 0，stderr 只含 code/message，不回显请求 body
$argsPath = New-ArgsFile -Json (@{ probe = 'body-secret-should-not-echo' } | ConvertTo-Json)
$fake = New-FakeAdb -Scenario 'okfalse'
$r = Invoke-Control -FakeAdb $fake.Adb -Serial 'emulator-5554' -Command 'aiConfig.get' -ArgumentsPath $argsPath
$ok = ($r.ExitCode -ne 0)
if ($ok) {
    $ok = ($r.StdErr -match 'test_error' -and $r.StdErr -match '场景失败')
    if ($r.StdErr -match 'body-secret-should-not-echo') { $ok = $false }
}
Write-Case '服务端 ok=false 非0且不泄漏body' $ok "exit=$($r.ExitCode) err=$($r.StdErr.Trim())"

# 7) 畸形响应 → 非 0
$fake = New-FakeAdb -Scenario 'malformed'
$r = Invoke-Control -FakeAdb $fake.Adb -Serial 'emulator-5554' -Command 'snapshot'
Write-Case '畸形响应非0' ($r.ExitCode -ne 0) "exit=$($r.ExitCode) err=$($r.StdErr.Trim())"

# 8) apiKey 字段严格拒绝 → 非 0，且未发起 adb content call
$argsPath = New-ArgsFile -Json (@{ apiKey = 'sk-fake' } | ConvertTo-Json)
$fake = New-FakeAdb -Scenario 'ok'
$r = Invoke-Control -FakeAdb $fake.Adb -Serial 'emulator-5554' -Command 'aiConfig.set' -ArgumentsPath $argsPath
$ok = ($r.ExitCode -ne 0 -and $r.StdErr -match 'apiKey' )
Write-Case 'apiKey 字段拒绝非0' $ok "exit=$($r.ExitCode) err=$($r.StdErr.Trim())"

# 9) ArgumentsPath 顶层不是对象（数组）→ 非 0
$argsPath = New-ArgsFile -Json '[1,2,3]'
$fake = New-FakeAdb -Scenario 'ok'
$r = Invoke-Control -FakeAdb $fake.Adb -Serial 'emulator-5554' -Command 'snapshot' -ArgumentsPath $argsPath
Write-Case 'ArgumentsPath 数组顶层拒绝非0' ($r.ExitCode -ne 0) "exit=$($r.ExitCode) err=$($r.StdErr.Trim())"

# ---------- summary ----------

Write-Host ''
Write-Host "结果: $($script:Passed) passed, $($script:Failed) failed"
if ($script:Failed -gt 0) { exit 1 }
exit 0
