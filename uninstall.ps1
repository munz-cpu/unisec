$ErrorActionPreference = 'Stop'
$installDir = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'UniSec'
$destination = Join-Path $installDir 'unisec.exe'
if (Test-Path -LiteralPath $destination -PathType Leaf) {
    Remove-Item -LiteralPath $destination
}
$previous = $destination + '.previous'
if (Test-Path -LiteralPath $previous -PathType Leaf) {
    Remove-Item -LiteralPath $previous
}
if ((Test-Path -LiteralPath $installDir -PathType Container) -and
    -not (Get-ChildItem -LiteralPath $installDir -Force | Select-Object -First 1)) {
    Remove-Item -LiteralPath $installDir
}

$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$kept = @($userPath -split ';' | Where-Object { $_ -and $_.Trim().Trim('"').TrimEnd('\') -ine $installDir })
if ($userPath -and ($kept -join ';') -cne $userPath) {
    [Environment]::SetEnvironmentVariable('Path', ($kept -join ';'), 'User')
}
$env:Path = ($env:Path -split ';' | Where-Object { $_.Trim().Trim('"').TrimEnd('\') -ine $installDir }) -join ';'

Write-Output 'UniSec removed. Restart open terminals to pick up the PATH change.'
