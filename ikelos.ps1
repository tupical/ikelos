# Windows x64: irm https://raw.githubusercontent.com/tupical/ikelos/main/ikelos.ps1 | iex
& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    if ($env:OS -ne 'Windows_NT' -or ![Environment]::Is64BitOperatingSystem) { throw 'Windows x64 required.' }
    $system = if ([Environment]::Is64BitProcess) { 'System32' } else { 'Sysnative' }
    $shell = Join-Path $env:SystemRoot "$system\WindowsPowerShell\v1.0\powershell.exe"
    $dir = Join-Path ([IO.Path]::GetTempPath()) ('ikelos-download-' + [guid]::NewGuid().ToString('N'))
    $null = [IO.Directory]::CreateDirectory($dir)
    $tls = [Net.ServicePointManager]::SecurityProtocol
    try {
        [Net.ServicePointManager]::SecurityProtocol = $tls -bor [Net.SecurityProtocolType]::Tls12
        $zip = Join-Path $dir 'release.zip'
        $url = 'https://github.com/tupical/ikelos/releases/download/v0.1.0-preview.10/IKELOS-Windows-x64.zip'
        Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip -TimeoutSec 120
        if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne 'b8d6b208c68f7a1ab50eeab92a990c5c1a1f262ec7feab74e464b6d3fff059bd') { throw 'IKELOS release checksum mismatch.' }
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [IO.Compression.ZipFile]::ExtractToDirectory($zip,$dir)
        Write-Host ("IKELOS " + ([Uri]$url).Segments[-2].TrimEnd('/'))
        & $shell -NoLogo -NoProfile -File (Join-Path $dir 'tui.ps1')
        if ($LASTEXITCODE) { throw "IKELOS terminal exited with code $LASTEXITCODE." }
    } finally {
        [Net.ServicePointManager]::SecurityProtocol = $tls
        Remove-Item -LiteralPath $dir -Recurse -Force
    }
}
