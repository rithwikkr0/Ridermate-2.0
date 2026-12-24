param([Parameter(Mandatory)][string]$PatchedApk)
$ErrorActionPreference = 'Stop'
$device='emulator-5576'
if ((adb devices) -match $device) {throw 'Port in use'}
$apk=(Resolve-Path $PatchedApk).Path
if ((Get-FileHash $apk).Hash -eq (Get-FileHash "$PSScriptRoot/RiderMate_2.0_Candidate.apk").Hash) {throw 'Rejecting archived APK'}
$emulator="$env:LOCALAPPDATA/Android/Sdk/emulator/emulator.exe"
$qa=New-Item -ItemType Directory -Path "$env:TEMP/riderQA-$([guid]::NewGuid())"
Copy-Item "$env:USERPROFILE/.android/avd/RiderMate_QA_AVD.avd/userdata-qemu.img" "$qa/userdata-qemu.img"
$p=Start-Process -FilePath $emulator -ArgumentList "-avd RiderMate_QA_AVD -read-only -data $qa/userdata-qemu.img -no-snapshot -no-window -no-audio -port 5576 -memory 2048 -cores 4 -gpu swiftshader_indirect" -WindowStyle Hidden -PassThru -RedirectStandardOutput "$PSScriptRoot/emulator.log" -RedirectStandardError "$PSScriptRoot/emulator-errors.log"
try {
  for($i=0;$i -lt 180;$i++){
    Start-Sleep -Seconds 3
    if($p.HasExited){throw 'Emulator stopped'}
    if((adb -s $device shell getprop sys.boot_completed 2>$null) -eq '1'){break}
  }
  if($i -ge 180){throw 'Boot timeout'}
  adb -s $device shell cmd connectivity airplane-mode enable
  adb -s $device shell svc data disable
  adb -s $device shell svc wifi disable
  Start-Sleep -Seconds 3
  if((adb -s $device shell settings get global airplane_mode_on) -ne '1' -or (adb -s $device shell ip route) -match 'default'){throw 'Offline state unconfirmed'}
  $package='com.ridermate.ridermate'
  if(adb -s $device shell pm path $package){throw 'App already present in base image'}
  $install=adb -s $device install -t $apk
  if($LASTEXITCODE -ne 0 -or !($install -match 'Success')){throw 'Install failed'}
  foreach($run in 'launch','restart','rotation'){
    if($run -eq 'rotation'){adb -s $device shell wm user-rotation lock 1}
    else{adb -s $device shell am start -W -n "$package/.MainActivity"}
    Start-Sleep -Seconds 15
    if(!(adb -s $device shell pidof $package)){throw 'App not running'}
    adb -s $device shell screencap -p "/sdcard/$run.png"
    adb -s $device pull "/sdcard/$run.png" "$PSScriptRoot/$run.png"
    if($run -eq 'launch'){adb -s $device shell am force-stop $package}
  }
}finally{
  if(!$p.HasExited){adb -s $device emu kill}
}
