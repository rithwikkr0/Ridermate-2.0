param([Parameter(Mandatory)][string]$Apk)
$ErrorActionPreference='Stop'
$packageName='com.ridermate.ridermate'
$previousStay=(adb shell settings get global stay_on_while_plugged_in).Trim()
function Read-LayoutTree {
  $path='/data/local/tmp/ridermate-layout-qa.xml'
  adb shell uiautomator dump $path | Out-Null
  try {
    [xml]$tree=(adb shell cat $path | Out-String)
    @($tree.SelectNodes('//node') | Where-Object package -EQ $packageName)
  } finally {
    adb shell rm -f $path
  }
}
function Find-LayoutControl([object[]]$tree,[string]$label){
  $tree | Where-Object {
    (($_.text+' '+$_.'content-desc').Trim() -match $label) -and $_.bounds
  } | Select-Object -First 1
}
function Read-LayoutBounds($node){
  if($null -eq $node){throw 'Expected app control is missing'}
  $parts=[regex]::Matches([string]$node.bounds,'\d+')
  if($parts.Count -ne 4){throw 'Invalid control bounds'}
  $parts | ForEach-Object {[int]$_.Value}
}
function Select-LayoutControl($node){
  $box=Read-LayoutBounds $node
  adb shell input tap ([int](($box[0]+$box[2])/2)) ([int](($box[1]+$box[3])/2))
}
function Save-LayoutEvidence([string]$file){
  if((adb shell dumpsys window | Select-String mCurrentFocus | Out-String) -notmatch $packageName){throw 'Expected RiderMate in the foreground'}
  $path='/data/local/tmp/ridermate-layout-qa.png'
  adb shell screencap -p $path
  try {
    adb pull $path "$PSScriptRoot/$file"
    if($LASTEXITCODE -ne 0){throw 'Screenshot transfer failed'}
  } finally {adb shell rm -f $path}
}
try {
  adb shell svc power stayon usb
  adb install -r $Apk
  if($LASTEXITCODE -ne 0){throw 'In-place candidate update failed'}
  adb shell input keyevent KEYCODE_WAKEUP
  adb shell cmd statusbar collapse
  adb shell wm dismiss-keyguard
  adb shell am force-stop $packageName
  adb shell am start -W -n "$packageName/.MainActivity"
  Start-Sleep -Seconds 2
  $dashboardTree=Read-LayoutTree
  if(!(Find-LayoutControl $dashboardTree 'Hello, QA')){throw 'Synthetic RiderMate profile is not visible'}
  'PASS: Release candidate upgrades in place and restores QA profile.'
  Select-LayoutControl (Find-LayoutControl $dashboardTree '^Memories$')
  Start-Sleep -Seconds 2
  $journalTree=Read-LayoutTree
  $fab=Find-LayoutControl $journalTree 'Add ride memory'
  $tab=Find-LayoutControl $journalTree '^Memories$'
  $fabBox=Read-LayoutBounds $fab
  $tabBox=Read-LayoutBounds $tab
  "Journal button bottom=$($fabBox[3]); Memories tab top=$($tabBox[1])"
  if($fabBox[3] -ge $tabBox[1]){throw 'Add memory action intersects tab area'}
  Save-LayoutEvidence 'physical-journal-release.png'
  Select-LayoutControl $fab
  Start-Sleep -Seconds 2
  $editorTree=Read-LayoutTree
  if(!(Find-LayoutControl $editorTree 'Create Memory|New Memory|Save Memory|Add Photos|Capture Moment|CAPTURE RIDE|Add a photo')) {
    $visibleText = $editorTree | ForEach-Object { ($_.text+' '+$_.'content-desc').Trim() } | Where-Object {$_ -and $_ -notmatch '@'} | Select-Object -First 15
    throw "Editor confirmation label unavailable. Visible controls: $($visibleText -join ', ')"
  }
  'PASS: Journal action above navigation and opens editor.'
  adb shell input keyevent 4
  Start-Sleep -Seconds 2
  $journalTree=Read-LayoutTree
  Select-LayoutControl (Find-LayoutControl $journalTree '^Home$')
  Start-Sleep -Seconds 2
  $dashboardTree=Read-LayoutTree
  Select-LayoutControl (Find-LayoutControl $dashboardTree '^Set arrival check-in$')
  Start-Sleep -Seconds 2
  $arrivalTree=Read-LayoutTree
  $message=Read-LayoutBounds (Find-LayoutControl $arrivalTree 'Arrival confirmed on this phone')
  $field=Read-LayoutBounds (Find-LayoutControl $arrivalTree 'Trusted contact')
  "Arrival confirmation bottom=$($message[3]); contact field top=$($field[1])"
  if($field[1] - $message[3] -lt 20){throw 'Arrival confirmation and field gap is too small'}
  Save-LayoutEvidence 'physical-arrival-release.png'
  'PASS: Arrival confirmation has clear spacing.'
} finally {
  if($previousStay -match '^\d+$'){adb shell settings put global stay_on_while_plugged_in $previousStay}
  "Airplane mode at end: $(adb shell settings get global airplane_mode_on)"
}
