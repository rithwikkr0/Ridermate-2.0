 . "$PSScriptRoot/common.ps1"
if(!(adb devices|Select-String "^$serial\s")){
 Start-Process -WindowStyle Hidden -FilePath "$env:LOCALAPPDATA/Android/Sdk/emulator/emulator.exe" -ArgumentList '-avd RiderMate_QA_AVD -port 5562 -no-window -no-snapshot -no-audio -gpu swiftshader_indirect -memory 1536 -cores 2 -read-only'
}
for($i=0;$i -lt 150;$i++){
 if((adb devices|Select-String "^$serial\s+device") -and (adb -s $serial shell getprop sys.boot_completed) -eq '1'){break}
 Start-Sleep 2
}
Assert-RiderEmulator
adb -s $serial shell cmd connectivity airplane-mode enable
adb -s $serial shell input keyevent 82
