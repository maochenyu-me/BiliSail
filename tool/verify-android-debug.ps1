[CmdletBinding()]
param(
  [Parameter(Mandatory)][string]$Apk,
  [Parameter(Mandatory)][string]$Version
)
$ErrorActionPreference = 'Stop'
# 二改开始：校验 Android arm64-v8a debug 包的包名、版本、ABI 与签名证书
. (Join-Path $PSScriptRoot 'android-version.ps1')
. (Join-Path $PSScriptRoot 'android-signing.ps1')

Confirm-AndroidDebugApk $Apk $Version | Out-Null
$archive = [System.IO.Compression.ZipFile]::OpenRead((Convert-Path -LiteralPath $Apk))
try {
  $abis = @($archive.Entries.FullName | Where-Object { $_ -match '^lib/' } |
    ForEach-Object { $_.Split('/')[1] } | Sort-Object -Unique)
  if ($abis.Count -ne 1 -or $abis[0] -cne 'arm64-v8a') { throw 'Debug APK has unexpected ABIs.' }
} finally { $archive.Dispose() }

$certificate = $env:ANDROID_SIGNING_CERTIFICATE_SHA256
if ($certificate -cnotmatch '^[0-9a-fA-F]{64}$') {
  throw 'Set ANDROID_SIGNING_CERTIFICATE_SHA256 before verifying the Android debug APK.'
}
$state = [pscustomobject]@{ Signing = 'configured-keystore'; ExpectedSha256 = $certificate }
$sha256 = Confirm-AndroidApkSigning $Apk $state
Write-Output "Verified Android debug APK: package=$AndroidDebugApplicationId, version=$Version, certificateSha256=$sha256"
# 二改结束
