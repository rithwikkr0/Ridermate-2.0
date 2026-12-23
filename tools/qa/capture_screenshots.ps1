param([string]$Session="repeat-$(Get-Date -Format yyyyMMdd-HHmmss)")
. "$PSScriptRoot/common.ps1"
Assert-RiderEmulator
if($Session -notmatch '^[a-zA-Z0-9_-]+$'){throw 'Invalid session name'}
Push-Location $repo
try{
 py tools/qa/sweep.py $Session
 if($LASTEXITCODE){throw 'Capture failed'}
 py tools/qa/sheet.py $Session
}finally{Pop-Location}
