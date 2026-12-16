# Windows x64 dev: irm https://raw.githubusercontent.com/tupical/ikelos/dev/ikelos.ps1 | iex
& {
    param([switch]$VerifyOnly)
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    if ($env:OS -ne 'Windows_NT' -or ![Environment]::Is64BitOperatingSystem) { throw 'Windows x64 required.' }
    $dir = Join-Path ([IO.Path]::GetTempPath()) ('ikelos-dev-' + [guid]::NewGuid().ToString('N'))
    $null = [IO.Directory]::CreateDirectory($dir)
    $tls = [Net.ServicePointManager]::SecurityProtocol
    try {
        [Net.ServicePointManager]::SecurityProtocol = $tls -bor [Net.SecurityProtocolType]::Tls12
        $zip = Join-Path $dir 'IKELOS.zip'
        $url = 'https://github.com/tupical/ikelos/releases/download/0.1.18-dev.3/IKELOS-Windows-x64.zip'
        Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip -TimeoutSec 180
        if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne 'c86757445147f843aa94c32f5c322b09f15293ebf4453999c294b9d50c79356d') { throw 'IKELOS dev checksum mismatch.' }
        if ($VerifyOnly) { 'IKELOS dev verified'; return }
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [IO.Compression.ZipFile]::ExtractToDirectory($zip,$dir)
        $app = Start-Process -FilePath (Join-Path $dir 'ikelos-gui.exe') -WorkingDirectory $dir -Wait -PassThru
        if ($app.ExitCode) { throw "IKELOS exited with code $($app.ExitCode)." }
    } finally {
        [Net.ServicePointManager]::SecurityProtocol = $tls
        Remove-Item -LiteralPath $dir -Recurse -Force
    }
} @args
