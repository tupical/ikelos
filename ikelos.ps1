# Windows x64: irm https://raw.githubusercontent.com/tupical/ikelos/main/ikelos.ps1 | iex
& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    if ($env:OS -ne 'Windows_NT' -or ![Environment]::Is64BitOperatingSystem) { throw 'Windows x64 required.' }
    $system = if ([Environment]::Is64BitProcess) { 'System32' } else { 'Sysnative' }
    $shell = Join-Path $env:SystemRoot "$system\WindowsPowerShell\v1.0\powershell.exe"
    $programs = if ($env:ProgramW6432) { $env:ProgramW6432 } else { $env:ProgramFiles }
    $terminal = Join-Path $programs 'IKELOS VPN Test\tui.ps1'
    $installer = New-Object -ComObject WindowsInstaller.Installer
    $product = '{7F56AD5F-6699-47A9-B1B1-FB0EC2E357AC}'
    if ($installer.ProductState($product) -ne 5 -or !(Test-Path -LiteralPath $terminal -PathType Leaf)) {
        $dir = Join-Path ([IO.Path]::GetTempPath()) ('ikelos-' + [guid]::NewGuid().ToString('N'))
        $null = [IO.Directory]::CreateDirectory($dir)
        $tls = [Net.ServicePointManager]::SecurityProtocol
        try {
            [Net.ServicePointManager]::SecurityProtocol = $tls -bor [Net.SecurityProtocolType]::Tls12
            $msi = Join-Path $dir 'IKELOS.msi'
            $url = 'https://github.com/tupical/ikelos/releases/download/v0.1.14/IKELOS-VPN-Windows-x64.msi'
            Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $msi -TimeoutSec 120
            if ((Get-FileHash -LiteralPath $msi -Algorithm SHA256).Hash -ne 'c6036203147c6ed3af2bafcb11982b61a9d3a0b346c077d1c88b6dd8c46476cb') { throw 'IKELOS installer checksum mismatch.' }
            $process = Start-Process -FilePath "$env:SystemRoot\$system\msiexec.exe" -ArgumentList @('/i', ('"{0}"' -f $msi), '/norestart') -PassThru -Wait
            if ($process.ExitCode -notin @(0,3010)) { throw "IKELOS installer exited with code $($process.ExitCode)." }
        } finally {
            [Net.ServicePointManager]::SecurityProtocol = $tls
            Remove-Item -LiteralPath $dir -Recurse -Force
        }
    }
    & $shell -NoLogo -NoProfile -File $terminal
    if ($LASTEXITCODE) { throw "IKELOS terminal exited with code $LASTEXITCODE." }
}
