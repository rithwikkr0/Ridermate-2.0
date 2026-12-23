$ErrorActionPreference='Stop'
$serial='emulator-5562'
$pkg='com.ridermate.ridermate'
$repo=(Resolve-Path "$PSScriptRoot/../..").Path
if(!(Test-Path "$repo/flutter/pubspec.yaml")){$repo='C:/Users/rithw/.codex/worktrees/ridermate-apk-safety/Ridermate-2.0'}
$env:ANDROID_SERIAL=$serial
$env:JAVA_HOME='C:/Program Files/Eclipse Adoptium/jdk-21.0.12.8-hotspot'
$env:Path="$env:JAVA_HOME/bin;$env:LOCALAPPDATA/Android/Sdk/platform-tools;C:/src/flutter/bin;$env:Path"
function Assert-RiderEmulator {
 if((adb -s $serial shell getprop ro.kernel.qemu) -ne '1'){throw 'Expected an Android emulator'}
 if((adb -s $serial emu avd name | Select-Object -First 1) -ne 'RiderMate_QA_AVD'){throw 'Unexpected AVD'}
}
