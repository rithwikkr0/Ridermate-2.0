$ErrorActionPreference='Stop'
$pkg='com.ridermate.ridermate'
$root=(Resolve-Path "$PSScriptRoot/../08_Demo_Video").Path
$remote='/data/local/tmp/ridermate-clean-mock.mp4'
$log=Join-Path $PSScriptRoot 'physical-mock-ride-demo.log'
$recordId=$null
$recorder=$null
$openedProviders=@()
function Set-QaLocation([double]$longitude){
 $point='12.971000,'+$longitude.ToString('0.000000',[Globalization.CultureInfo]::InvariantCulture)
 adb shell "cmd location providers set-test-provider-location gps --location $point --accuracy 4; cmd location providers set-test-provider-location network --location $point --accuracy 4; cmd location providers set-test-provider-location fused --location $point --accuracy 4"
}
function Confirm-RiderMate {
 if((adb shell dumpsys window | Select-String mCurrentFocus | Out-String) -notmatch [regex]::Escape($pkg)){throw 'RiderMate is no longer in foreground'}
}
function Save-Marker([string]$label){
 Confirm-RiderMate
 "$([math]::Round($timer.Elapsed.TotalSeconds,1)) $label" | Tee-Object -Append $log
}
function Read-QaText {
 $xml='/data/local/tmp/ridermate-mock-demo.xml'
 adb shell uiautomator dump $xml | Out-Null
 try {
  [xml]$tree=(adb shell cat $xml | Out-String)
  ($tree.SelectNodes('//node') | Where-Object package -EQ $pkg | ForEach-Object {$_.text; $_.'content-desc'}) -join ' '
 } finally {adb shell rm -f $xml}
}
try {
 if(adb shell pidof screenrecord){throw 'Another screen recording is active'}
 adb shell input keyevent KEYCODE_WAKEUP
 adb shell cmd statusbar collapse
 adb shell wm dismiss-keyguard
 adb shell svc power stayon usb
 adb shell cmd connectivity airplane-mode enable
 adb shell svc wifi disable
 adb shell svc data disable
 if((adb shell settings get global airplane_mode_on) -ne '1' -or (adb shell ip route show default) -or (adb shell ip -6 route show default)){throw 'Offline guard failed'}
 adb shell cmd appops set com.android.shell android:mock_location allow
 foreach($provider in 'gps','network','fused'){
  adb shell cmd location providers add-test-provider $provider --supportsAltitude --supportsSpeed --supportsBearing
  if($LASTEXITCODE -ne 0){throw "Could not configure $provider"}
  $openedProviders+= $provider
  adb shell cmd location providers set-test-provider-enabled $provider true
 }
 adb shell cmd location set-location-enabled true
 adb shell pm grant $pkg android.permission.ACCESS_COARSE_LOCATION
 adb shell pm grant $pkg android.permission.ACCESS_FINE_LOCATION
 Set-QaLocation 77.59
 adb shell am force-stop $pkg
 adb shell am start -W -n "$pkg/.MainActivity"
 Start-Sleep -Seconds 2
 Confirm-RiderMate
 adb shell input tap 325 2260
 foreach($i in 1..6){Set-QaLocation 77.59; Start-Sleep -Milliseconds 650}
 if((Read-QaText) -notmatch 'START SOLO RIDE'){throw 'Route Planning did not offer Start Solo Ride'}
 $adbExecutable=(Get-Command adb).Source
 $recorder=Start-Process -FilePath $adbExecutable -ArgumentList @('shell','screenrecord','--size','1080x2400','--bit-rate','7M','--time-limit','140',$remote) -WindowStyle Hidden -PassThru
 $timer=[Diagnostics.Stopwatch]::StartNew()
 Start-Sleep -Seconds 1
 $recordId=(adb shell pidof screenrecord | Select-Object -First 1).Trim()
 if($recordId -notmatch '^\d+$'){throw 'Recorder PID was not confirmed'}
 Save-Marker 'Route Planning'
 adb shell input tap 540 2000
 foreach($i in 0..18){
  Set-QaLocation (77.59+$i*0.000070)
  Start-Sleep -Milliseconds 900
 }
 Save-Marker 'Tracking complete'
 $tracking=Read-QaText
 if($tracking -notmatch 'SOLO' -or $tracking -notmatch 'END RIDE'){throw 'Solo ride HUD not visible'}
 adb shell input tap 775 2240
 Start-Sleep -Milliseconds 550
 Save-Marker 'End Ride dialog'
 adb shell input tap 705 1440
 Start-Sleep -Seconds 2
 Save-Marker 'Ride Summary'
 $summary=Read-QaText
 if($summary -notmatch 'Ride Summary'){throw 'Ride Summary was not shown'}
 $match=[regex]::Match($summary,'\b\d+m \d+s\b')
 if(!$match.Success){throw 'Summary duration unavailable'}
 $duration=$match.Value
 "Summary duration $duration" | Tee-Object -Append $log
 # The controller has already stored the completed ride. Skip the known misleading success screen.
 adb shell am force-stop $pkg
 adb shell am start -W -n "$pkg/.MainActivity"
 Start-Sleep -Seconds 2
 Save-Marker 'Home after cold restart'
 adb shell input tap 865 1940
 Start-Sleep -Seconds 2
 Save-Marker 'Ride History after restart'
 $history=Read-QaText
 if($history -notmatch 'Ride History' -or !$history.Contains($duration)){throw 'Matching ride duration not found after restart'}
 'PASS: Recorded mock ride and matching saved entry after cold restart.' | Tee-Object -Append $log
 Start-Sleep -Seconds 2
} finally {
 if($recordId -match '^\d+$'){adb shell kill -2 $recordId}
 if($recorder){$null=$recorder.WaitForExit(6000)}
 if($recordId){
  adb pull $remote (Join-Path $root 'media/ride-mock-clean-raw.mp4')
  adb shell rm -f $remote
 }
 adb shell am force-stop $pkg
 adb shell pm revoke $pkg android.permission.ACCESS_FINE_LOCATION
 adb shell pm revoke $pkg android.permission.ACCESS_COARSE_LOCATION
 adb shell cmd location set-location-enabled false
 foreach($provider in $openedProviders){adb shell cmd location providers remove-test-provider $provider}
 adb shell cmd appops set com.android.shell android:mock_location default
 adb shell settings put global stay_on_while_plugged_in 0
 adb shell cmd connectivity airplane-mode disable
 adb shell svc wifi disable
 adb shell svc data enable
 "Restored. Airplane mode $(adb shell settings get global airplane_mode_on). No call, messaging or share action used." | Tee-Object -Append $log
}
