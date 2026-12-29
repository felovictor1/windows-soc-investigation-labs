# Set the parent folder containing your CASE-XXX folders (defaults to current folder)
$RootPath = "."

# Subfolders to create inside each case folder
$SubFolders = @(
    "Evidence\Original",
    "Evidence\Working",
    "Timeline",
    "Screenshots",
    "Notes",
    "Report"
)

# Find all folders matching "CASE-*" and create the subfolders
Get-ChildItem -Path $RootPath -Directory -Filter "CASE-*" | ForEach-Object {
    $CaseFolder = $_.FullName
    foreach ($Sub in $SubFolders) {
        $TargetPath = Join-Path -Path $CaseFolder -ChildPath $Sub
        if (-not (Test-Path -Path $TargetPath)) {
            New-Item -Path $TargetPath -ItemType Directory -Force | Out-Null
            Write-Host "Created: $TargetPath" -ForegroundColor Green
        } else {
            Write-Host "Exists:  $TargetPath" -ForegroundColor DarkGray
        }
    }
}
