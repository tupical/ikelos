# Windows x64 dev: irm https://raw.githubusercontent.com/tupical/ikelos/dev/ikelos.ps1 | iex
& {
    param([switch]$VerifyOnly)
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    if ($env:OS -ne 'Windows_NT' -or ![Environment]::Is64BitOperatingSystem) { throw 'Windows x64 required.' }
    $system = if ([Environment]::Is64BitProcess) { 'System32' } else { 'Sysnative' }
    $shell = Join-Path $env:SystemRoot "$system\WindowsPowerShell\v1.0\powershell.exe"
    $dir = Join-Path ([IO.Path]::GetTempPath()) ('ikelos-dev-' + [guid]::NewGuid().ToString('N'))
    $null = [IO.Directory]::CreateDirectory($dir)
    $tls = [Net.ServicePointManager]::SecurityProtocol
    try {
        [Net.ServicePointManager]::SecurityProtocol = $tls -bor [Net.SecurityProtocolType]::Tls12
        $zip = Join-Path $dir 'IKELOS.zip'
        $url = 'https://github.com/tupical/ikelos/releases/download/0.1.18-dev.1/IKELOS-Windows-x64.zip'
        Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip -TimeoutSec 180
        if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne '8fb43bbb7351e2fe103d733d9d27e90ed9819bcf1a54fb57299b24c10fa84a4e') { throw 'IKELOS dev checksum mismatch.' }
        if ($VerifyOnly) { 'IKELOS dev verified'; return }
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [IO.Compression.ZipFile]::ExtractToDirectory($zip,$dir)
        & $shell -NoLogo -NoProfile -File (Join-Path $dir 'tui.ps1')
        if ($LASTEXITCODE) { throw "IKELOS terminal exited with code $LASTEXITCODE." }
    } finally {
        [Net.ServicePointManager]::SecurityProtocol = $tls
        Remove-Item -LiteralPath $dir -Recurse -Force
    }
} @args
