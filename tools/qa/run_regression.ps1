param([switch]$WithEmulator)
. "$PSScriptRoot/common.ps1"
$checks=@()
Push-Location "$repo/flutter"
try{
 flutter analyze --no-pub
 $checks+=$LASTEXITCODE
 flutter test --no-pub --reporter expanded --concurrency=2
 $checks+=$LASTEXITCODE
 Set-Location "$repo/backend"
 py -m pytest -q
 $checks+=$LASTEXITCODE
 if($WithEmulator){
  & "$PSScriptRoot/start_emulator.ps1"
  & "$PSScriptRoot/install_candidate.ps1"
  & "$PSScriptRoot/run_ui_tests.ps1"
 }
}finally{Pop-Location}
if($checks|Where-Object {$_ -ne 0}){throw 'Review failed checks above'}
