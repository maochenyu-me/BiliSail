$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'android-version.ps1')
$checks = 0
function Assert-Code([string]$Version, [int]$Expected) {
  $actual = Get-AndroidVersionCode $Version
  if ($actual -ne $Expected) { throw "$Version encoded as $actual, expected $Expected." }
  $script:checks++
}
function Assert-Rejected([scriptblock]$Action) {
  $rejected = $false
  try { & $Action | Out-Null } catch { $rejected = $true }
  if (!$rejected) { throw 'Invalid version or manifest was accepted.' }
  $script:checks++
}

Assert-Code '0.0.0+1' 1
Assert-Code '0.5.5+0' 5500
Assert-Code '1.0.2+0' 10200
Assert-Code '0.5.3+7' 5307
Assert-Code '0.5.5+2' 5502
Assert-Code '0.5.5+99' 5599
Assert-Code '0.5.6+1' 5601
Assert-Code '0.5.9+99' 5999
Assert-Code '0.6.0+1' 6001
Assert-Code '0.9.9+99' 9999
Assert-Code '1.0.0+1' 10001
Assert-Code '209999.9.9+99' 2099999999
foreach ($invalid in @(
  '0.0.0+0',
  '0.10.0+1', '0.0.10+1', '0.5.5+100', '0.5.5+00',
  '210000.0.0+1', '999999999999999999999999999999999999.0.0+1',
  '-1.0.0+1', '0.5.5+-1', '00.5.5+1', '0.05.5+1', '0.5.05+1',
  '0.5.5+01', '0.5.5', '0.5.5-rc+1', '0.5.5+2 ', ''
)) { Assert-Rejected { Get-AndroidVersionCode $invalid } }
if ((Get-AndroidVersionCode '0.5.5+2') -le 2007) { throw 'Cannot upgrade the historical arm64 APK.' }
$checks++

if ((Get-AndroidVersionCode '1.0.2+0') -le (Get-AndroidVersionCode '0.5.7+5')) { throw 'Cannot upgrade the previous release.' }
$checks++
# 二改开始：Android 包名改为 bili.smay.bfq，并补充 debug 包校验用例
$zeroBuild = "package: name='bili.smay.bfq' versionCode='10200' versionName='1.0.2'"
if ((ConvertFrom-AndroidApkBadging $zeroBuild '1.0.2+0') -ne 10200) { throw 'Zero-build APK rejected.' }
$checks++
Assert-Rejected { ConvertFrom-AndroidApkBadging ($zeroBuild.Replace("'10200'", "'10201'")) '1.0.2+0' }

$valid = "package: name='bili.smay.bfq' versionCode='5502' versionName='0.5.5' platformBuildVersionName='16'"
if ((ConvertFrom-AndroidApkBadging $valid '0.5.5+2') -ne 5502) { throw 'Valid APK rejected.' }
$checks++
foreach ($invalidReport in @(
  $valid.Replace("'5502'", "'7502'"), # Accidental ABI offset.
  $valid.Replace("'5502'", "'2002'"), # Old build-number-only encoding.
  $valid.Replace("'5502'", "'2'"),
  $valid.Replace("'0.5.5'", "'0.5.4'"),
  $valid.Replace("'bili.smay.bfq'", "'another.app'"),
  $valid.Replace("'bili.smay.bfq'", "'dev.bilisail.bilisail'"),
  $valid.Replace("'bili.smay.bfq'", "'bili.smay.bfq.debug'"),
  "$valid`napplication-debuggable`r`n",
  'not an APK manifest'
)) { Assert-Rejected { ConvertFrom-AndroidApkBadging $invalidReport '0.5.5+2' } }

$debugValid = @(
  "package: name='bili.smay.bfq.debug' versionCode='5502' versionName='0.5.5' platformBuildVersionName='16'"
  'application-debuggable'
  "native-code: 'arm64-v8a'"
) -join "`n"
if ((ConvertFrom-AndroidDebugBadging $debugValid '0.5.5+2') -ne 5502) { throw 'Valid debug APK rejected.' }
$checks++
foreach ($invalidReport in @(
  $debugValid.Replace("'bili.smay.bfq.debug'", "'bili.smay.bfq'"),
  $debugValid.Replace("'bili.smay.bfq.debug'", "'bili.smay.bfq.test'"),
  $debugValid.Replace("`napplication-debuggable", ''),
  $debugValid.Replace("'5502'", "'5503'"),
  $debugValid.Replace("'0.5.5'", "'0.5.4'"),
  $debugValid.Replace("native-code: 'arm64-v8a'", "native-code: 'arm64-v8a' 'armeabi-v7a'"),
  'not an APK manifest'
)) { Assert-Rejected { ConvertFrom-AndroidDebugBadging $invalidReport '0.5.5+2' } }
# 二改结束
Write-Output "Android version checks passed: $checks"
