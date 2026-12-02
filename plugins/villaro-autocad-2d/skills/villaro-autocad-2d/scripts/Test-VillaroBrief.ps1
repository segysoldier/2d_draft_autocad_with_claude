# Windows PowerShell 5.1. Validate the approved brief before a new CAD write.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$RecordPath,
    [Parameter(Mandatory)][string]$DrawingPath
)

$ErrorActionPreference = 'Stop'
$file = Get-Item -LiteralPath $RecordPath
if ($file.PSIsContainer) { throw 'Select the saved Villaro project record.' }
$record = Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
$brief = $record.brief
$issues = [Collections.Generic.List[string]]::new()

function ConvertTo-WorkingPath([string]$value) {
    if ($value -notmatch '^(?:[A-Za-z]:[\\/]|\\\\[^\\]+\\[^\\]+\\)' -or
        [IO.Path]::GetExtension($value) -ine '.dwg') { return }
    [IO.Path]::GetFullPath($value)
}

if ($record.schema_version -ne 1) { $issues.Add('Use the current Villaro job record shape.') }
if ([string]::IsNullOrWhiteSpace($record.job_id)) { $issues.Add('Record the job ID.') }
if ([string]::IsNullOrWhiteSpace($record.item)) { $issues.Add('Record the furniture item.') }
$planned = ConvertTo-WorkingPath $record.drawing_path
$intended = ConvertTo-WorkingPath $DrawingPath
if (!$planned -or !$intended -or $planned -ine $intended) {
    $issues.Add('Match the approved record to the full target DWG path.')
}
if (($brief.version -isnot [int] -and $brief.version -isnot [long]) -or $brief.version -lt 1 -or
    $record.approval.brief_version -ne $brief.version -or
    [string]::IsNullOrWhiteSpace($record.approval.user_response)) {
    $issues.Add('Record the user approval for this brief version.')
}
if ($brief.sources -isnot [array] -or $brief.sources.Count -eq 0) {
    $issues.Add('Record at least one design source.')
}
if ([string]::IsNullOrWhiteSpace($brief.front) -or [string]::IsNullOrWhiteSpace($brief.datum)) {
    $issues.Add('Record the front direction and the datum.')
}
if ($brief.views -isnot [array] -or $brief.views.Count -eq 0) {
    $issues.Add('Record the views the brief calls for.')
}
if ($brief.features -isnot [array] -or $brief.features.Count -eq 0) {
    $issues.Add('Record the feature inventory for the drawing.')
}
foreach ($property in 'width_or_length', 'depth', 'height') {
    $value = $brief.overall_mm.$property
    if (($value -isnot [int] -and $value -isnot [long] -and $value -isnot [double] -and $value -isnot [decimal]) -or
        [double]::IsNaN($value) -or [double]::IsInfinity($value) -or $value -le 0) {
        $issues.Add("Record a positive overall $property in millimetres.")
    }
}
if ($brief.unresolved_required -isnot [array]) {
    $issues.Add('Use an array for unresolved required inputs.')
} elseif ($brief.unresolved_required.Count -gt 0) {
    $issues.Add('Resolve required inputs in the approved drawing scope: ' + ($brief.unresolved_required -join ', '))
}
if ($issues.Count -gt 0) { throw ($issues -join [Environment]::NewLine) }

[pscustomobject]@{
    Job = $record.job_id
    BriefVersion = $brief.version
    Drawing = $planned
    ReadyForNewDrawing = $true
}
