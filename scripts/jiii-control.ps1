<#
.SYNOPSIS
  Jiii 开发版直接控制（ADB content call）客户端。

.DESCRIPTION
  按 docs/DEBUG-CONTROL-CONTRACT.md（起点 581fb4a）调用开发版 DebugControl provider。
  不点击、不用 GUI；不安装、不启动 AVD、不授予权限、不联网。
  依赖：已安装的 debug 包、设备在线且可 run-as、开发者已按要求授予权限。

.NOTES
  仅 serial 必须显式传入；adb 路径默认取 PATH 中的 adb，可用 -AdbPath 注入
  指向可执行文件或兼容假实现的脚本（测试用 fake adb 是 *.ps1）。
#>
#Requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Serial,

    [Parameter(Mandatory = $true)]
    [ValidateSet(
        'snapshot',
        'apps',
        'saveRules',
        'feedback',
        'commitDraft',
        'setEnabled',
        'aiConfig.get',
        'aiConfig.set'
    )]
    [string]$Command,

    # UTF-8 JSON 文件。顶层必须是 JSON 对象；无参数时省略或传 {}。
    [string]$ArgumentsPath,

    # adb 可执行文件或包装脚本路径；默认 'adb'（PATH）。
    [string]$AdbPath = 'adb'
)

Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'

$script:DebugPackage = 'com.mindful.android.jiii.debug'
$script:CallUri = "content://$($script:DebugPackage).debugcontrol"
$script:MaxRequestBytes = 64 * 1024
$script:SecretFieldPattern = 'api[_-]?key|secret|token|password|passwd|authorization|credential'
$script:RunAsUserArg = '--user'

function ConvertTo-SystemTextJson {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)] $Value,
        [Parameter(Mandatory = $true)] [string]$Stage
    )

    Add-Type -AssemblyName System.Text.Json
    $options = [System.Text.Json.JsonSerializerOptions]::new()
    $options.MaxDepth = 64

    # ConvertFrom-Json 在 PS7.4+ 产出 OrderedDictionary，旧版产出 PSCustomObject；统一转为可序列化结构。
    function Convert-Node {
        param($Node)
        if ($null -eq $Node) { return $null }
        if ($Node -is [System.Collections.IDictionary]) {
            $map = [System.Collections.Generic.Dictionary[string, object]]::new(
                [System.StringComparer]::Ordinal)
            foreach ($key in $Node.Keys) {
                $map[$key] = Convert-Node $Node[$key]
            }
            return $map
        }
        if ($Node -is [System.Collections.IEnumerable] -and $Node -isnot [string]) {
            $list = [System.Collections.Generic.List[object]]::new()
            foreach ($item in $Node) { $list.Add((Convert-Node $item)) }
            return $list
        }
        if ($Node -is [pscustomobject] -and -not ($Node -is [ValueType]) -and -not ($Node -is [string])) {
            $map = [System.Collections.Generic.Dictionary[string, object]]::new(
                [System.StringComparer]::Ordinal)
            foreach ($prop in $Node.PSObject.Properties) {
                $map[$prop.Name] = Convert-Node $prop.Value
            }
            return $map
        }
        return $Node
    }

    try {
        $normalized = Convert-Node $Value
        return [System.Text.Json.JsonSerializer]::Serialize($normalized, $options)
    }
    catch {
        throw "$Stage JSON 序列化失败: $($_.Exception.Message)"
    }
}

function Get-ObjectProperties {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)] $InputObject)

    $pairs = [System.Collections.Generic.List[object]]::new()
    if ($InputObject -is [System.Collections.IDictionary]) {
        foreach ($key in $InputObject.Keys) {
            $pairs.Add([pscustomobject]@{ Name = [string]$key; Value = $InputObject[$key] })
        }
        return $pairs
    }
    if ($InputObject -is [psobject] -and -not ($InputObject -is [ValueType]) -and
        -not ($InputObject -is [string]) -and -not ($InputObject -is [System.Collections.IEnumerable])) {
        foreach ($prop in $InputObject.PSObject.Properties) {
            $pairs.Add([pscustomobject]@{ Name = $prop.Name; Value = $prop.Value })
        }
        return $pairs
    }
    return $pairs
}

function Test-ForbiddenSecretFields {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)] $Node,
        [Parameter(Mandatory = $true)] [string]$Path
    )

    if ($null -eq $Node) { return }
    if ($Node -is [System.Collections.IDictionary]) {
        foreach ($key in $Node.Keys) {
            $name = [string]$key
            if ($name -match $script:SecretFieldPattern) {
                throw "arguments 字段 '$Path.$name' 疑似密钥/凭证字段，按协议拒绝发送。"
            }
            Test-ForbiddenSecretFields -Node $Node[$key] -Path "$Path.$name"
        }
        return
    }
    if ($Node -is [System.Collections.IEnumerable] -and $Node -isnot [string]) {
        $i = 0
        foreach ($item in $Node) {
            Test-ForbiddenSecretFields -Node $item -Path "$Path[$i]"
            $i++
        }
        return
    }
    if ($Node -is [psobject] -and -not ($Node -is [ValueType]) -and -not ($Node -is [string])) {
        foreach ($prop in $Node.PSObject.Properties) {
            if ($prop.Name -match $script:SecretFieldPattern) {
                throw "arguments 字段 '$Path.$($prop.Name)' 疑似密钥/凭证字段，按协议拒绝发送。"
            }
            Test-ForbiddenSecretFields -Node $prop.Value -Path "$Path.$($prop.Name)"
        }
    }
}

function Get-CommandArguments {
    [CmdletBinding()]
    param([string]$Path)

    if ([string]::IsNullOrWhiteSpace($Path)) {
        return [ordered]@{}
    }
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        throw "ArgumentsPath 不存在或不是文件: $Path"
    }

    $raw = [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
    if ($raw.Length -eq 0 -or $raw -match '^\s*$') {
        throw "ArgumentsPath 文件为空，必须提供 JSON 对象或 {}: $Path"
    }

    $parsed = $null
    try {
        $parsed = $raw | ConvertFrom-Json -Depth 64 -ErrorAction Stop
    }
    catch {
        throw "ArgumentsPath 不是合法 JSON: $($_.Exception.Message)"
    }
    if ($null -eq $parsed) {
        throw 'ArgumentsPath 顶层必须是 JSON 对象（允许 {}），不允许 null。'
    }
    if ($parsed -is [System.Collections.IEnumerable] -and $parsed -isnot [string] -and
        -not ($parsed -is [System.Collections.IDictionary])) {
        throw 'ArgumentsPath 顶层必须是 JSON 对象（允许 {}），不允许数组/标量。'
    }
    if ($parsed -is [ValueType] -or $parsed -is [string]) {
        throw 'ArgumentsPath 顶层必须是 JSON 对象（允许 {}），不允许标量。'
    }

    Test-ForbiddenSecretFields -Node $parsed -Path 'arguments'
    return $parsed
}

function Invoke-Adb {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)] [string[]]$AdbArgs)

    $psi = [System.Diagnostics.ProcessStartInfo]::new()
    $psi.FileName = $AdbPath
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    $psi.StandardErrorEncoding = [System.Text.Encoding]::UTF8
    foreach ($arg in $AdbArgs) { [void]$psi.ArgumentList.Add($arg) }

    $proc = $null
    try {
        $proc = [System.Diagnostics.Process]::Start($psi)
        if ($null -eq $proc) { throw '进程创建返回 null。' }
        $stderrTask = $proc.StandardError.ReadToEndAsync()
        $stdout = $proc.StandardOutput.ReadToEnd()
        $proc.WaitForExit()
        $stderr = $stderrTask.GetAwaiter().GetResult()
        return [pscustomobject]@{
            ExitCode = $proc.ExitCode
            StdOut   = $stdout
            StdErr   = $stderr
        }
    }
    catch {
        throw "adb 调用失败（$AdbPath）: $($_.Exception.Message)"
    }
    finally {
        if ($null -ne $proc) { $proc.Dispose() }
    }
}

function Test-AdbReady {
    [CmdletBinding()]
    param()

    $probe = Invoke-Adb -AdbArgs @('-s', $Serial, 'get-state')
    if ($probe.ExitCode -ne 0) {
        throw "adb get-state 失败（exit $($probe.ExitCode)）。设备离线、未授权或 serial 不存在：$Serial"
    }
    if (($probe.StdOut -replace '\s', '') -ne 'device') {
        throw "设备 $Serial 状态不是 device（实际: $($probe.StdOut.Trim())）。"
    }

    $runAs = Invoke-Adb -AdbArgs @(
        '-s', $Serial, 'shell',
        'run-as', $script:DebugPackage, $script:RunAsUserArg, '0', 'true'
    )
    if ($runAs.ExitCode -ne 0) {
        throw "run-as 检查失败（exit $($runAs.ExitCode)）。需已安装的 debuggable 包 $($script:DebugPackage)；不自动安装/授权。"
    }
}

function ConvertTo-JiiiRequestJson {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)] [string]$RequestId,
        [Parameter(Mandatory = $true)] [string]$Cmd,
        [Parameter(Mandatory = $true)] $Arguments
    )

    $payload = [ordered]@{
        requestId = $RequestId
        command   = $Cmd
        arguments = $Arguments
    }
    return ConvertTo-SystemTextJson -Value $payload -Stage '请求'
}

function Invoke-DebugControlCall {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)] [string]$RequestId,
        [Parameter(Mandatory = $true)] [string]$Cmd,
        [Parameter(Mandatory = $true)] $Arguments
    )

    $requestJson = ConvertTo-JiiiRequestJson -RequestId $RequestId -Cmd $Cmd -Arguments $Arguments
    $requestBytes = [System.Text.Encoding]::UTF8.GetBytes($requestJson)
    if ($requestBytes.Length -gt $script:MaxRequestBytes) {
        throw "请求超过 64KiB（$($requestBytes.Length) bytes），按协议拒绝发送。"
    }
    $requestB64 = [Convert]::ToBase64String($requestBytes)

    $adbArgs = @(
        '-s', $Serial,
        'shell', 'content', 'call',
        '--uri', $script:CallUri,
        '--method', 'execute',
        '--arg', $requestB64
    )
    $call = Invoke-Adb -AdbArgs $adbArgs
    if ($call.ExitCode -ne 0) {
        throw "adb content call 失败（exit $($call.ExitCode)）。"
    }

    return $call.StdOut
}

function ConvertFrom-ResultB64 {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)] [string]$AdbStdout)

    $trimmed = $AdbStdout.Trim()
    if ($trimmed -notmatch 'result_b64=([A-Za-z0-9+/=]+)') {
        throw '设备响应缺少 result_b64（畸形响应）。'
    }
    $b64 = $Matches[1]
    $bytes = $null
    try {
        $bytes = [Convert]::FromBase64String($b64)
    }
    catch {
        throw 'result_b64 不是合法 base64。'
    }
    $jsonText = [System.Text.Encoding]::UTF8.GetString($bytes)
    $parsed = $null
    try {
        $parsed = $jsonText | ConvertFrom-Json -Depth 64 -ErrorAction Stop
    }
    catch {
        throw "result_b64 解码后不是合法 JSON: $($_.Exception.Message)"
    }
    if ($null -eq $parsed) { throw 'result_b64 解析为 null。' }
    return $parsed
}

function Assert-Response {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)] $Response,
        [Parameter(Mandatory = $true)] [string]$ExpectedRequestId
    )

    $props = @{}
    foreach ($p in (Get-ObjectProperties -InputObject $Response)) { $props[$p.Name] = $p.Value }

    if (-not $props.ContainsKey('requestId') -or [string]$props['requestId'] -ne $ExpectedRequestId) {
        throw '响应 requestId 与请求不一致（可能串线或伪造响应）。'
    }
    if (-not $props.ContainsKey('ok')) {
        throw '响应缺少 ok 字段。'
    }
    if ($props['ok'] -eq $true) {
        if (-not $props.ContainsKey('result')) {
            return [pscustomobject]@{}
        }
        return $props['result']
    }
    if ($props['ok'] -eq $false) {
        $code = 'unknown_error'
        $message = '服务端返回 ok=false 但未提供标准 error 对象'
        if ($props.ContainsKey('error') -and $null -ne $props['error']) {
            $errProps = @{}
            foreach ($p in (Get-ObjectProperties -InputObject $props['error'])) { $errProps[$p.Name] = $p.Value }
            if ($errProps.ContainsKey('code')) { $code = [string]$errProps['code'] }
            if ($errProps.ContainsKey('message')) { $message = [string]$errProps['message'] }
        }
        throw "服务端错误 [$code] $message"
    }
    throw '响应 ok 字段不是布尔值。'
}

try {
    if (-not (Get-Command $AdbPath -ErrorAction SilentlyContinue) -and
        -not (Test-Path -LiteralPath $AdbPath -PathType Leaf)) {
        throw "找不到 adb: $AdbPath（用 -AdbPath 指定显式路径）。"
    }

    $arguments = Get-CommandArguments -Path $ArgumentsPath
    Test-AdbReady

    $requestId = [guid]::NewGuid().ToString()
    $adbStdout = Invoke-DebugControlCall -RequestId $requestId -Cmd $Command -Arguments $arguments
    $response = ConvertFrom-ResultB64 -AdbStdout $adbStdout
    $result = Assert-Response -Response $response -ExpectedRequestId $requestId

    $out = [ordered]@{
        requestId = $requestId
        command   = $Command
        ok        = $true
        result    = $result
    }
    ConvertTo-SystemTextJson -Value $out -Stage '输出'
    exit 0
}
catch {
    [Console]::Error.WriteLine("jiii-control: $($_.Exception.Message)")
    exit 1
}
