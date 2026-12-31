# Shared by CI preparation, packaging and offline version-boundary checks.
# 二改开始：Android 正式包包名改为 bili.smay.bfq，debug 包名在其后追加 .debug
$AndroidApplicationId = 'bili.smay.bfq'
$AndroidDebugApplicationId = "$AndroidApplicationId.debug"
# 二改结束
function Get-AndroidVersionCode([string]$Version) {
  if ($Version -cnotmatch '^(0|[1-9][0-9]*)\.([0-9])\.([0-9])\+(0|[1-9][0-9]?)$') {
    throw 'Android version must be major.minor.patch+build: minor/patch 0..9, build 0..99.'
  }
  $major = [System.Numerics.BigInteger]::Parse($Matches[1])
  if ($major -gt 209999) { throw 'Android compact versionCode must not exceed 2100000000.' }
  $code = [int]($major * 10000 + [int]$Matches[2] * 1000 + [int]$Matches[3] * 100 + [int]$Matches[4])
  if ($code -eq 0) { throw 'Android versionCode must be positive; use a nonzero version component.' }
  return $code
}

function ConvertFrom-AndroidApkBadging([string]$Report, [string]$Version) {
  if ($Report -match '(?m)^application-debuggable\s*$') { throw 'Release APK must not be debuggable.' }
  $expectedCode = Get-AndroidVersionCode $Version
  $expectedName = $Version.Split('+')[0]
  $package = [regex]::Match($Report, "(?m)^package: name='([^']+)' versionCode='([0-9]+)' versionName='([^']+)'")
  if (!$package.Success -or $package.Groups[1].Value -cne $AndroidApplicationId -or
      $package.Groups[2].Value -cne [string]$expectedCode -or
      $package.Groups[3].Value -cne $expectedName) {
    throw "APK manifest must contain $AndroidApplicationId, versionName=$expectedName, versionCode=$expectedCode. Actual package entry: $($package.Value)"
  }
  return $expectedCode
}

function Get-AndroidAapt {
  $sdkRoot = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { $env:ANDROID_SDK_ROOT }
  if (!$sdkRoot) { throw 'Set ANDROID_HOME or ANDROID_SDK_ROOT to verify the APK version.' }
  $toolName = if ($IsWindows) { 'aapt.exe' } else { 'aapt' }
  $versions = Get-ChildItem -LiteralPath (Join-Path $sdkRoot 'build-tools') -Directory |
    Sort-Object { $_.Name -as [version] } -Descending
  $tool = $versions | ForEach-Object { Join-Path $_.FullName $toolName } |
    Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
  if (!$tool) { throw 'Android SDK aapt was not found.' }
  return $tool
}

function Confirm-AndroidApkVersion([string]$Package, [string]$Version) {
  $tool = Get-AndroidAapt
  $report = & $tool dump badging $Package
  if ($LASTEXITCODE -ne 0) { throw 'Could not read APK manifest version.' }
  return ConvertFrom-AndroidApkBadging ($report -join [Environment]::NewLine) $Version
}

# 二改开始：新增 debug 包（bili.smay.bfq.debug、仅 arm64-v8a、可调试）的版本与包名校验
function ConvertFrom-AndroidDebugBadging([string]$Report, [string]$Version) {
  if ($Report -notmatch '(?m)^application-debuggable\s*$') { throw 'Debug APK must be debuggable.' }
  $expectedCode = Get-AndroidVersionCode $Version
  $expectedName = $Version.Split('+')[0]
  $package = [regex]::Match($Report, "(?m)^package: name='([^']+)' versionCode='([0-9]+)' versionName='([^']+)'")
  if (!$package.Success -or $package.Groups[1].Value -cne $AndroidDebugApplicationId -or
      $package.Groups[2].Value -cne [string]$expectedCode -or
      $package.Groups[3].Value -cne $expectedName) {
    throw "Debug APK manifest must contain $AndroidDebugApplicationId, versionName=$expectedName, versionCode=$expectedCode. Actual package entry: $($package.Value)"
  }
  $native = [regex]::Matches($Report, "(?m)^native-code:[ \t]*(.*)$")
  if ($native.Count -ne 1 -or $native[0].Groups[1].Value.Trim() -cne "'arm64-v8a'") {
    throw 'Debug APK must contain only arm64-v8a.'
  }
  return $expectedCode
}

function Confirm-AndroidDebugApk([string]$Package, [string]$Version) {
  $tool = Get-AndroidAapt
  $report = & $tool dump badging $Package
  if ($LASTEXITCODE -ne 0) { throw 'Could not read debug APK manifest version.' }
  return ConvertFrom-AndroidDebugBadging ($report -join [Environment]::NewLine) $Version
}
# 二改结束
