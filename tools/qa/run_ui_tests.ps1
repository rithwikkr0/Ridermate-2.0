param([ValidateSet('Compact','Budget','Standard','Large','Tablet')]$Device='Compact',[ValidateSet('1','1.25','1.5','2')]$Scale='1')
. "$PSScriptRoot/common.ps1"
Assert-RiderEmulator
$size=@{Compact='320x568';Budget='360x640';Standard='390x844';Large='432x960';Tablet='800x1280'}[$Device]
$font=adb -s $serial shell settings get system font_scale
$old=adb -s $serial shell wm size|Select-String 'Override size'
try{
 adb -s $serial shell wm size $size
 adb -s $serial shell settings put system font_scale $Scale
 $folder="repeat-$Device-$Scale-$(Get-Date -Format yyyyMMdd-HHmmss)"
 py "$PSScriptRoot/sweep.py" $folder /home /ride /garage /profile /safety/settings /rides /nav/route /settings
 if($LASTEXITCODE){throw 'Route checks failed'}
}finally{
 if($old){adb -s $serial shell wm size (($old.Line -split ': ')[1])}else{adb -s $serial shell wm size reset}
 adb -s $serial shell settings put system font_scale $font
}
