. "$PSScriptRoot/common.ps1"
Push-Location $repo
try{
 py -X utf8 tools/qa/report.py
 if($LASTEXITCODE){throw 'Report generation failed'}
}finally{Pop-Location}
