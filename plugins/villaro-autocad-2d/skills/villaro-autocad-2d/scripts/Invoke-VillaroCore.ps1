# Run a CAD script on a staged DWG and wait for its own worker to finish.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$DrawingPath,
    [Parameter(Mandatory)][string]$ScriptPath,
    [string[]]$ExpectedOutput = @(),
    [switch]$ReadOnly,
    [switch]$ReuseReadOnlyResult,
    [string[]]$InspectionInputs = @(),
    [ValidateRange(2,86400)][int]$IdleSeconds = 300,
    [ValidateRange(2,86400)][int]$TimeoutSeconds = 1800
)
$ErrorActionPreference = 'Stop'
function Test-RejectedAnswer([string]$line) {
    return $line -match '(?im)^\s*(?:Yes or No, please\.|Invalid option keyword\.)\s*$'
}
function Test-CadScriptError([string]$text) {
    return $text -match '(?im)^\s*(?:;\s*error:|Unknown command |Command:\s+\S+ Unknown command )'
}
function Read-ConsoleTail([string]$path) {
    $stream = [IO.File]::Open($path,'Open','Read','ReadWrite')
    try {
        $null = $stream.ReadByte(); $second = $stream.ReadByte()
        $stream.Position = [Math]::Max([long]0,($stream.Length -band (-bnot [long]1))-8192)
        $encoding = if ($second -eq 0 -or $second -eq 254) { [Text.Encoding]::Unicode } else { [Text.Encoding]::UTF8 }
        $reader = [IO.StreamReader]::new($stream,$encoding,$true)
        try { $reader.ReadToEnd() } finally { $reader.Dispose() }
    } finally { $stream.Dispose() }
}
$exe = Join-Path $env:ProgramFiles 'Autodesk\AutoCAD 2024\accoreconsole.exe'
$drawing = Get-Item -LiteralPath $DrawingPath
$script = Get-Item -LiteralPath $ScriptPath
if ($drawing.Extension -ine '.dwg' -or $script.Extension -ine '.scr' -or !(Test-Path -LiteralPath $exe -PathType Leaf)) {
    throw 'Supply a staged DWG, a CAD script, and an installed AutoCAD 2024 Core Console.'
}
$expected = @{}
foreach ($path in $ExpectedOutput) {
    $full = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($path)
    $prior = Get-Item -LiteralPath $full -ErrorAction SilentlyContinue
    if ($prior -and $prior.PSIsContainer) { throw "Expected a file: $full" }
    $expected[$full] = if ($prior) { "$($prior.Length)/$($prior.LastWriteTimeUtc.Ticks)" } else { $null }
}
if ($ReuseReadOnlyResult -and (!$ReadOnly -or !$expected.Count)) {
    throw 'Read-only result reuse needs -ReadOnly and at least one expected inspection receipt.'
}
if ($ReuseReadOnlyResult) {
    foreach ($path in $expected.Keys) {
        if ([IO.Path]::GetExtension($path) -notin @('.txt', '.json', '.csv', '.tsv')) {
            throw 'Read-only result reuse is for data receipts. Run geometry and plot jobs without reuse.'
        }
    }
}
$gate = [Threading.Mutex]::new($false, 'Local\Villaro-AutoCAD-CoreConsole-2024')
$acquired = $false
$worker = $null
try {
    try { $acquired = $gate.WaitOne(0) } catch [Threading.AbandonedMutexException] { $acquired = $true }
    if (!$acquired) { throw 'A supervised Villaro Core Console job is already running. Wait for its exit before starting another.' }
    if ($ReuseReadOnlyResult) {
        $cacheHelper = Join-Path $PSScriptRoot 'VillaroReadOnlyReceipt.ps1'
        . $cacheHelper
        $engine = Get-Item -LiteralPath $exe
        $inputs = @($drawing.FullName, $script.FullName, $PSCommandPath, $cacheHelper,
            (Join-Path $PSScriptRoot 'VillaroCoreWorker.cs'))
        $inputs += @($InspectionInputs | ForEach-Object { (Get-Item -LiteralPath $_).FullName })
        $outputs = @($expected.Keys)
        foreach ($path in $outputs) {
            if ($inputs -contains $path) { throw "An inspection receipt cannot overwrite its input: $path" }
        }
        $cache = $script.FullName + '.villaro-readonly.json'
        if ($outputs -contains $cache) { throw 'Choose an inspection output other than the internal reuse receipt.' }
        $signature = Get-VillaroInspectionSignature $engine $inputs $outputs
        $prior = Find-VillaroInspectionResult $cache $signature $outputs
        if ($prior) { $prior; return }
    }
    if (!('Villaro.Autocad.CoreWorker' -as [type])) { Add-Type -Path (Join-Path $PSScriptRoot 'VillaroCoreWorker.cs') }
    $runId = [Guid]::NewGuid().ToString('N')
    $base = Join-Path $script.DirectoryName ("villaro-core-" + $runId)
    $runScript = $base + '.scr'
    $runLog = $base + '.log'
    $runInfo = $base + '.json'
    $marker = 'VILLARO-END-' + $runId
    # Latin-1 is a reversible byte mapping for BOM-less SCR files (including UTF-8).
    # StreamReader preserves explicit BOM encodings. Only the ASCII epilogue is added.
    $reader = [IO.StreamReader]::new($script.FullName, [Text.Encoding]::GetEncoding(28591), $true)
    try { $body = $reader.ReadToEnd(); $encoding = $reader.CurrentEncoding } finally { $reader.Dispose() }
    $tail = [regex]::Match($body, '(?im)^[ \t]*[_.]*quit[ \t]*(?:\r?\n[ \t]*_?(?:yes|no|y|n)[ \t]*)?(?:\r?\n[ \t]*)*\z')
    $quit = "_.QUIT`r`n"
    if ($tail.Success) {
        $quit = $tail.Value.TrimEnd() + "`r`n"
        $body = $body.Substring(0,$tail.Index)
    } elseif ($ReadOnly) { $quit += "_Yes`r`n" }
    if ($body.Length -gt 0 -and !$body.EndsWith("`n")) { $body += "`r`n" }
    $end = '(progn (princ "\n' + $marker + '") (princ))'
    [IO.File]::WriteAllText($runScript, $body + $end + "`r`n" + $quit, $encoding)
    $worker = [Villaro.Autocad.CoreWorker]::new($exe,$drawing.FullName,$runScript,$runLog,$script.DirectoryName,[bool]$ReadOnly)
    $record = [ordered]@{Run=$runId; Pid=$worker.Id; Drawing=$drawing.FullName; Script=$script.FullName; Log=$runLog;
        StartedUtc=[DateTime]::UtcNow.ToString('o'); Status='running'; ExitConfirmed=$false; Reused=$false}
    [IO.File]::WriteAllText($runInfo, ($record | ConvertTo-Json))
    $elapsed = [Diagnostics.Stopwatch]::StartNew()
    $progress = $elapsed.Elapsed
    $lastBytes = -1
    try {
        while (!$worker.Wait(500)) {
            $bytes = ([IO.FileInfo]::new($runLog)).Length
            if ($bytes -ne $lastBytes) {
                $progress = $elapsed.Elapsed; $lastBytes = $bytes
                if ($bytes -gt 0) {
                    $tailText = Read-ConsoleTail $runLog
                    if (Test-RejectedAnswer $tailText) {
                        throw "AutoCAD rejected a scripted prompt answer. See $runLog"
                    }
                    if (Test-CadScriptError $tailText) {
                        throw "AutoCAD reported a script error. See $runLog"
                    }
                }
            }
            if ($elapsed.Elapsed.TotalSeconds -ge $TimeoutSeconds) { throw "Core Console exceeded its total time limit. See $runLog" }
            if (($elapsed.Elapsed-$progress).TotalSeconds -ge $IdleSeconds) { throw "Core Console stopped writing progress. See $runLog" }
            if ($bytes -gt 128MB) { throw "Core Console produced excessive console output. See $runLog" }
        }
        $code = $worker.ExitCode()
        if ($code -ne 0) { throw "Core Console exit code $code. See $runLog" }
        # Core Console 2024 normally writes UTF-16LE without a BOM.
        $stream = [IO.File]::OpenRead($runLog)
        try {
            $null = $stream.ReadByte(); $second = $stream.ReadByte(); $stream.Position = 0
            $logEncoding = if ($second -eq 0) { [Text.Encoding]::Unicode } else { [Text.Encoding]::UTF8 }
            $reader = [IO.StreamReader]::new($stream,$logEncoding,$true)
            try {
                $complete = $false
                while ($null -ne ($line = $reader.ReadLine())) {
                    if ($line.Trim() -ceq $marker) { $complete = $true }
                    if ((Test-RejectedAnswer $line) -or (Test-CadScriptError $line)) {
                        throw "AutoCAD reported a script error. See $runLog"
                    }
                }
            } finally { $reader.Dispose() }
        } finally { $stream.Dispose() }
        if (!$complete) { throw "Script did not reach its final command. Inspect the last prompt in $runLog" }
        foreach ($path in $expected.Keys) {
            $file = Get-Item -LiteralPath $path -ErrorAction SilentlyContinue
            if (!$file -or !$file.Length -or $expected[$path] -eq "$($file.Length)/$($file.LastWriteTimeUtc.Ticks)") {
                throw "Output is missing, empty or stale: $path"
            }
        }
        $record.Status = 'completed'
    } catch { $record.Status = 'failed'; throw }
    finally {
        $worker.Dispose()
        $worker = $null
        $record.ExitConfirmed = $true
        $record['EndedUtc'] = [DateTime]::UtcNow.ToString('o')
        [IO.File]::WriteAllText($runInfo, ($record | ConvertTo-Json))
    }
    if ($ReuseReadOnlyResult) {
        try {
            $after = Get-VillaroInspectionSignature (Get-Item -LiteralPath $exe) $inputs $outputs
            if ($after -ceq $signature) { Save-VillaroInspectionResult $cache $signature $outputs $record }
        } catch {
            Write-Verbose "Inspection succeeded. Its result could not be saved for reuse: $($_.Exception.Message)"
        }
    }
    [pscustomobject]$record
} finally {
    try { if ($worker) { $worker.Dispose() } }
    finally { if ($acquired) { $gate.ReleaseMutex() }; $gate.Dispose() }
}
