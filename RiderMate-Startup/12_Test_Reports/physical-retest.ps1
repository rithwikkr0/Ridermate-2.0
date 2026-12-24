param([string]$Apk, [switch]$RequireOffline)
$ErrorActionPreference='Stop'
$packageName='com.ridermate.ridermate'
function Get-RiderMateUiText {
  $capture='/data/local/tmp/ridermate-qa-retest.xml'
  adb shell uiautomator dump $capture | Out-Null
  [xml]$tree=(adb shell cat $capture | Out-String)
  adb shell rm $capture
  @($tree.SelectNodes('//node') | Where-Object package -EQ $packageName | ForEach-Object {$_.text; $_.'content-desc'})
}
$stayBefore=(adb shell settings get global stay_on_while_plugged_in).Trim()
try {
  if($RequireOffline -and ((adb shell settings get global airplane_mode_on) -ne '1' -or (adb shell ip route show default) -or (adb shell ip -6 route show default))){throw 'Offline state unconfirmed. The script does not change radio settings.'}
  if($Apk){
    adb install -r $Apk
    if($LASTEXITCODE -ne 0){throw 'Upgrade failed. Preserving the existing install.'}
  }
  adb shell svc power stayon usb
  adb shell input keyevent KEYCODE_WAKEUP
  adb shell cmd statusbar collapse
  adb shell wm dismiss-keyguard
  adb shell am force-stop $packageName
  adb shell am start -W -n "$packageName/.MainActivity"
  Start-Sleep -Seconds 3
  $dashboardUi=Get-RiderMateUiText
  if(($dashboardUi -join ' ') -notmatch 'Hello, QA'){throw 'Dashboard UI unavailable. Verify phone unlock and foreground.'}
  foreach($text in 'GPS ON','SYNCED','98% READY','Morning Ascent'){
    if(($dashboardUi -join ' ').Contains($text)){throw "Misleading dashboard text still displayed: $text"}
  }
  if(($dashboardUi -join ' ') -notmatch 'LOCATION SERVICES DISABLED'){throw 'GPS-disabled fixture not confirmed'}
  'PASS: Cold start, returning profile and corrected dashboard status.'
  adb shell screencap -p /data/local/tmp/ridermate-qa-after.png
  adb pull /data/local/tmp/ridermate-qa-after.png "$PSScriptRoot/physical-dashboard-after.png"
  adb shell rm /data/local/tmp/ridermate-qa-after.png
  adb shell "input tap 951 2075; sleep 1; screencap -p /data/local/tmp/ridermate-qa-back.png; input keyevent 4"
  adb pull /data/local/tmp/ridermate-qa-back.png "$PSScriptRoot/physical-sos-back-before.png"
  adb shell rm /data/local/tmp/ridermate-qa-back.png
  Start-Sleep -Seconds 7
  if(((Get-RiderMateUiText) -join ' ') -notmatch 'Hello, QA'){throw 'Home did not reappear after Back'}
  'PASS: Home remains visible past SOS countdown after Android Back.'
  adb shell input tap 322 2260
  Start-Sleep -Seconds 5
  $route=(Get-RiderMateUiText) -join ' '
  if($route -notmatch 'Route unavailable' -or $route -match '15.4 km|24 min'){throw 'Route failure copy not verified'}
  'PASS: Location unavailable. Route estimate suppressed.'
} finally {
  if($stayBefore -match '^\d+$'){adb shell settings put global stay_on_while_plugged_in $stayBefore}
}


