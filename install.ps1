param([string]$Source)

$ErrorActionPreference = 'Stop'
if (-not $Source) {
    $Source = Join-Path $PSScriptRoot 'unisec.exe'
    if (-not (Test-Path -LiteralPath $Source -PathType Leaf)) {
        $Source = Join-Path $PSScriptRoot '..\dist\win-x64\unisec.exe'
    }
}
if (-not (Test-Path -LiteralPath $Source -PathType Leaf)) {
    throw 'unisec.exe is missing. Publish the project or use -Source with the executable path.'
}

$installDir = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'UniSec'
$destination = Join-Path $installDir 'unisec.exe'
New-Item -Path $installDir -ItemType Directory -Force | Out-Null
if ((Resolve-Path -LiteralPath $Source).ProviderPath -ine $destination) {
    Copy-Item -LiteralPath $Source -Destination $destination -Force
}

$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$entries = @($userPath -split ';' | Where-Object { $_ })
if (-not ($entries | Where-Object { $_.Trim().Trim('"').TrimEnd('\') -ieq $installDir })) {
    [Environment]::SetEnvironmentVariable('Path', (($entries + $installDir) -join ';'), 'User')
}
if (-not ($env:Path -split ';' | Where-Object { $_.Trim().Trim('"').TrimEnd('\') -ieq $installDir })) {
    $env:Path += ';' + $installDir
}

Write-Output "Installed $destination. Restart open terminals to pick up the PATH change."
