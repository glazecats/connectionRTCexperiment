param(
  [Parameter(Mandatory = $true)]
  [string]$ConfigPath,

  [string]$Distro = "Ubuntu-24.04"
)

function Convert-ToWslPath {
  param(
    [Parameter(Mandatory = $true)]
    [string]$WindowsPath
  )

  $resolved = [System.IO.Path]::GetFullPath($WindowsPath)
  $drive = $resolved.Substring(0, 1).ToLowerInvariant()
  $rest = $resolved.Substring(2).Replace('\', '/')
  return "/mnt/$drive$rest"
}

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$rootDir = [System.IO.Path]::GetFullPath((Join-Path $scriptDir ".."))

$configFullPath = [System.IO.Path]::GetFullPath(
  (Join-Path $rootDir $ConfigPath)
)
if (-not (Test-Path -LiteralPath $configFullPath)) {
  throw "Config file not found: $configFullPath"
}

$scriptWslPath = Convert-ToWslPath -WindowsPath (Join-Path $scriptDir "run_peerconnection_wsl.sh")
$configWslPath = Convert-ToWslPath -WindowsPath $configFullPath

& wsl.exe -d $Distro -e sh -lc "bash '$scriptWslPath' '$configWslPath'"
