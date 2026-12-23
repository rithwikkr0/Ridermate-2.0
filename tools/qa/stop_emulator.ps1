. "$PSScriptRoot/common.ps1"
Assert-RiderEmulator
adb -s $serial emu kill
