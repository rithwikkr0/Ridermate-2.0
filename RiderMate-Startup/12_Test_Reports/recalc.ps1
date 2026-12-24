$ErrorActionPreference='Stop'
$excel=New-Object -ComObject Excel.Application
$excel.Visible=$false
$excel.DisplayAlerts=$false
$excel.AutomationSecurity=3
try{
foreach($file in Get-ChildItem "$PSScriptRoot/../11_Final_Submission" -Filter '*.xlsx'){
$book=$excel.Workbooks.Open($file.FullName,0,$true)
try{
Write-Output "$($file.Name) $($book.Worksheets.Count)"
if($book.Worksheets.Count -eq 13){
$dashboard=$book.Worksheets.Item(1)
$inputs=$book.Worksheets.Item(2)
$scenarios=$book.Worksheets.Item(12)
foreach($i in 3..6){
$name=$scenarios.Cells.Item($i,1).Value2
$inputs.Range('B3').Value2=[double]($i-2)
$excel.CalculateFull()
$values=$dashboard.Range('B4:B9').Value2
Write-Output "$name $($values -join ', ')"
if($values[4,1] -ne 0 -or $values[5,1] -ne 0 -or $values[6,1] -ne 0){throw "Bridge error"}
}
}
}finally{$book.Close($false)}
}
}finally{$excel.Quit()}

