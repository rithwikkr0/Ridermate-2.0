param([string]$Apk)
. "$PSScriptRoot/common.ps1"
Assert-RiderEmulator
if(!$Apk){$Apk="$repo/flutter/build/app/outputs/flutter-apk/app-release.apk"}
adb -s $serial install -r $Apk
if($LASTEXITCODE){throw 'Upgrade failed. Data preserved.'}
adb -s $serial shell am start -W -S -n "$pkg/.MainActivity"
