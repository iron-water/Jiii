param(
    [ValidateSet('Dependencies', 'Analyze', 'Test', 'Build')]
    [string]$Task = 'Analyze',
    [string]$FlutterRoot = 'C:\Projects\Jiii\.tools\flutter',
    [string]$AndroidSdk = 'C:\Users\mio\AppData\Local\Android\Sdk',
    [string]$JavaRoot = 'C:\Program Files\Android\openjdk\jdk-21.0.8'
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$flutterExe = Join-Path $FlutterRoot 'bin\flutter.bat'
if (-not (Test-Path -LiteralPath $flutterExe)) { throw "Flutter SDK not found: $FlutterRoot" }
$env:JAVA_HOME = $JavaRoot
$env:ANDROID_HOME = $AndroidSdk
$env:ANDROID_SDK_ROOT = $AndroidSdk
$env:CI = 'true'
$env:FLUTTER_SUPPRESS_ANALYTICS = 'true'
$env:PATH = "$JavaRoot\bin;$FlutterRoot\bin;$env:PATH"
Push-Location (Join-Path $projectRoot 'app')
try {
    switch ($Task) {
        'Dependencies' { & $flutterExe pub get }
        'Analyze' { & $flutterExe analyze --no-pub lib/features/supervision test/features/supervision }
        'Test' { & $flutterExe test --no-pub test/features/supervision }
        'Build' { & $flutterExe build apk --debug --no-pub }
    }
    if ($LASTEXITCODE -ne 0) { throw "Flutter $Task failed with exit code $LASTEXITCODE" }
} finally { Pop-Location }
