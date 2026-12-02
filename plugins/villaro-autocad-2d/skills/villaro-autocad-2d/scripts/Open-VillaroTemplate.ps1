# Runs in Windows PowerShell 5.1. Creates a new model from the installed Villaro A3 DWT.
$ErrorActionPreference = 'Stop'
$template = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../assets/Villaro-A3-Furniture.dwt')).Path
try {
    $app = [Runtime.InteropServices.Marshal]::GetActiveObject('AutoCAD.Application.24.3')
} catch {
    throw 'Open full AutoCAD 2024 with a drawing under this Windows account, then try again.'
}
if (!$app.GetAcadState().IsQuiescent) {
    throw 'AutoCAD is busy. Finish its current command or close its dialog, then try again.'
}
$doc = $app.Documents.Add($template)
for ($attempt = 0; $attempt -lt 8; $attempt++) {
    try {
        $name = $doc.Name
        $units = $doc.GetVariable('INSUNITS')
        $dimStyle = $doc.GetVariable('DIMSTYLE')
        $dimColour = $doc.Layers.Item('V-DIM').Color
    } catch {
        Start-Sleep -Milliseconds 250
        continue
    }
    if ($units -ne 4 -or $dimStyle -ne 'V-DIM-LIN' -or $dimColour -ne 1) {
        throw "A drawing was created as $name. Verify the units, dimension style and colour in AutoCAD."
    }
    [pscustomobject]@{ Drawing = $name; Units = 'mm'; DimensionStyle = $dimStyle; Template = $template }
    return
}
throw 'AutoCAD created a new template tab but is still busy. Inspect that tab before running this script again.'
