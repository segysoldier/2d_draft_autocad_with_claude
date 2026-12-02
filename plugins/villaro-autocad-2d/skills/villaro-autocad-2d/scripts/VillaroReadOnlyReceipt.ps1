# Functions for repeat inspections of a saved, staged drawing. Load only for read-only result reuse.
function Get-VillaroFileSnapshot([string[]]$Paths) {
    foreach ($path in ($Paths | Sort-Object -Unique)) {
        $file = Get-Item -LiteralPath $path
        if ($file.PSIsContainer) { throw "Expected an input or output file: $path" }
        [ordered]@{Path=$file.FullName; Hash=(Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash}
    }
}

function Get-VillaroInspectionSignature($Engine, [string[]]$Inputs, [string[]]$Outputs) {
    [ordered]@{
        Engine = $Engine.FullName
        EngineStamp = "$($Engine.Length)/$($Engine.LastWriteTimeUtc.Ticks)"
        Inputs = @(Get-VillaroFileSnapshot $Inputs)
        ExpectedPaths = @($Outputs | Sort-Object)
    } | ConvertTo-Json -Depth 5 -Compress
}

function Get-VillaroInspectionOutputs([string[]]$Paths) {
    foreach ($path in $Paths) {
        $file = Get-Item -LiteralPath $path -ErrorAction SilentlyContinue
        if (!$file -or $file.PSIsContainer -or $file.Length -eq 0) { return }
    }
    ConvertTo-Json -InputObject @(Get-VillaroFileSnapshot $Paths) -Depth 4 -Compress
}

function Find-VillaroInspectionResult([string]$CachePath, [string]$Signature, [string[]]$Outputs) {
    if (!(Test-Path -LiteralPath $CachePath -PathType Leaf)) { return }
    try {
        $saved = Get-Content -LiteralPath $CachePath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($saved.Version -ne 1 -or $saved.Signature -cne $Signature -or
            $saved.Result.Status -ne 'completed' -or $saved.Result.ExitConfirmed -ne $true) { return }
        $current = Get-VillaroInspectionOutputs $Outputs
        if (!$current -or $current -cne $saved.Outputs) { return }
        [pscustomobject]@{
            Status = 'completed'
            Reused = $true
            ExitConfirmed = $true
            SourceRun = $saved.Result.Run
            Drawing = $saved.Result.Drawing
            Script = $saved.Result.Script
            Log = $saved.Result.Log
        }
    } catch {
        Write-Verbose "The earlier inspection receipt could not be reused: $($_.Exception.Message)"
    }
}

function Save-VillaroInspectionResult([string]$CachePath, [string]$Signature, [string[]]$Outputs, $Result) {
    $snapshot = Get-VillaroInspectionOutputs $Outputs
    if (!$snapshot) { return }
    $receipt = [ordered]@{Version=1; Signature=$Signature; Outputs=$snapshot; Result=$Result}
    $temporary = $CachePath + '.' + [Guid]::NewGuid().ToString('N') + '.tmp'
    try {
        [IO.File]::WriteAllText($temporary, ($receipt | ConvertTo-Json -Depth 6), [Text.Encoding]::UTF8)
        Move-Item -LiteralPath $temporary -Destination $CachePath -Force
    } finally {
        if (Test-Path -LiteralPath $temporary -PathType Leaf) { Remove-Item -LiteralPath $temporary -Force }
    }
}
