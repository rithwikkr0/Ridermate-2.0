$ErrorActionPreference='Stop'
$pkg='com.ridermate.ridermate'
$apk=Join-Path $PSScriptRoot 'RiderMate_2.0_Release_Candidate.apk'
$expected=(Get-FileHash -LiteralPath $apk).Hash
$apkInfo=(adb shell pm path $pkg | Select-Object -First 1)
if($apkInfo -notmatch '^package:(/data/app/.+/base\.apk)$'){throw 'Cannot identify the installed APK'}
if(((adb shell sha256sum $Matches[1]) -split '\s+')[0] -ne $expected){throw 'Installed APK hash mismatch'}
"Installed release SHA-256 $expected"
$initialWifi=(adb shell settings get global wifi_on).Trim()
$initialData=(adb shell settings get global mobile_data).Trim()
$initialStay=(adb shell settings get global stay_on_while_plugged_in).Trim()
$remoteXml='/data/local/tmp/ridermate-offline-final.xml'
$remotePng='/data/local/tmp/ridermate-offline-final.png'
function Confirm-Offline {
  if((adb shell settings get global airplane_mode_on) -ne '1' -or (adb shell ip route show default) -or (adb shell ip -6 route show default)){throw 'Could not confirm airplane mode and absence of default routes'}
}
function Get-QaUi {
  adb shell uiautomator dump $remoteXml | Out-Null
  [xml]$tree=(adb shell cat $remoteXml | Out-String)
  ($tree.SelectNodes('//node') | Where-Object package -EQ $pkg | ForEach-Object {$_.text; $_.'content-desc'}) -join ' '
}
function Start-OfflineRiderMate {
  adb shell am start -W -n "$pkg/.MainActivity"
  if($LASTEXITCODE -ne 0){throw 'Android launch command failed'}
  Start-Sleep -Seconds 2
  if((Get-QaUi) -notmatch 'Hello, QA'){throw 'Synthetic RiderMate dashboard is not visible'}
  Confirm-Offline
}
function Save-QaScreen([string]$name){
  adb shell screencap -p $remotePng
  adb pull $remotePng (Join-Path $PSScriptRoot $name)
  if($LASTEXITCODE -ne 0){throw 'Screenshot transfer failed'}
}
$sosAttempted=$false
try {
  adb shell svc power stayon usb
  adb shell input keyevent KEYCODE_WAKEUP
  adb shell cmd statusbar collapse
  adb shell wm dismiss-keyguard
  adb shell cmd connectivity airplane-mode enable
  adb shell svc wifi disable
  adb shell svc data disable
  Start-Sleep -Seconds 2
  Confirm-Offline
  'Airplane mode on. No IPv4 or IPv6 default route.'
  adb shell am force-stop $pkg
  Start-OfflineRiderMate
  $before=(adb shell pidof $pkg).Trim()
  if(!$before){throw 'First app process missing'}
  'PASS: Offline launch reached the QA Rider dashboard.'
  Save-QaScreen 'physical-final-offline-launch.png'
  adb shell am force-stop $pkg
  if(adb shell pidof $pkg){throw 'Force-stop did not stop the app'}
  Start-OfflineRiderMate
  $after=(adb shell pidof $pkg).Trim()
  if(!$after -or $after -eq $before){throw 'A new process was not confirmed'}
  "PASS: Offline restart restored QA Rider in a new process ($before to $after)."
  Save-QaScreen 'physical-final-offline-restart.png'
  Confirm-Offline
  $sosAttempted=$true
  adb shell 'input tap 951 2075; sleep 1; screencap -p /data/local/tmp/ridermate-offline-final.png; input tap 540 1540'
  adb pull $remotePng (Join-Path $PSScriptRoot 'physical-final-offline-countdown.png')
  if($LASTEXITCODE -ne 0){throw 'Countdown evidence transfer failed'}
  Start-Sleep -Seconds 7
  if((Get-QaUi) -notmatch 'Hello, QA'){throw 'Home did not return after the cancellation tap'}
  Confirm-Offline
  Save-QaScreen 'physical-final-offline-cancel-return.png'
  'Returned to Home after tapping Cancel SOS. Countdown image review required to confirm the synthetic contact and countdown.'
  $sosAttempted=$false
} finally {
  if($sosAttempted){adb shell am force-stop $pkg}
  adb shell rm -f $remoteXml $remotePng
  adb shell cmd connectivity airplane-mode disable
  adb shell svc wifi $(if($initialWifi -eq '1'){'enable'}else{'disable'})
  adb shell svc data $(if($initialData -eq '1'){'enable'}else{'disable'})
  if($initialStay -match '^\d+$'){adb shell settings put global stay_on_while_plugged_in $initialStay}
  $end=(adb shell settings get global airplane_mode_on).Trim()
  "Airplane mode at end: $end"
  if($end -ne '0'){throw 'Airplane mode restoration failed'}
}
