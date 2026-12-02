[CmdletBinding()]
param(
    [switch]$ValidateOnly,
    [switch]$SkipClaudeCode,
    [switch]$SkipClaudeDesktop
)

# Windows PowerShell 5.1. Installs the Villaro AutoCAD skill and registers its
# local MCP connector for Claude Code and the Claude desktop app.
$ErrorActionPreference = 'Stop'
$ServerName = 'villaro-autocad'
$SkillName = 'villaro-autocad-2d'
$PluginRoot = Join-Path $PSScriptRoot "plugins/$SkillName"
$Utf8 = New-Object Text.UTF8Encoding $false

function Confirm-Payload {
    $manifest = Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'payload-sha256.json') | ConvertFrom-Json
    $entries = @($manifest.PSObject.Properties)
    foreach ($entry in $entries) {
        if ($entry.Name -notmatch '^(skills/villaro-autocad-2d|connector/AutoCAD2024)/[a-zA-Z0-9_ ./-]+$' -or
            $entry.Name -match '(?:^|/)\.\.(?:/|$)') {
            throw "Unexpected payload path: $($entry.Name)"
        }
        $file = Join-Path $PluginRoot $entry.Name
        if (!(Test-Path -LiteralPath $file -PathType Leaf) -or
            (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $entry.Value) {
            throw "Missing or changed package file: $($entry.Name). Extract the complete ZIP again."
        }
    }
    $entries
}

function Backup-Item([string]$path, [string]$backupRoot, [string]$label) {
    if (!(Test-Path -LiteralPath $path)) { return }
    $target = Join-Path $backupRoot $label
    [void][IO.Directory]::CreateDirectory((Split-Path -Parent $target))
    Copy-Item -LiteralPath $path -Destination $target -Recurse -Force
    Write-Host "  Backed up $path"
}

function Read-JsonObject([string]$path) {
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        $text = [IO.File]::ReadAllText($path)
        if ($text.Trim()) {
            try { return ($text | ConvertFrom-Json) }
            catch { throw "Could not read $path as JSON. Fix or move that file, then run setup again." }
        }
    }
    New-Object PSObject
}

function Set-McpServer([string]$configPath, [hashtable]$server) {
    $config = Read-JsonObject $configPath
    if (!$config.PSObject.Properties['mcpServers']) {
        $config | Add-Member -NotePropertyName mcpServers -NotePropertyValue (New-Object PSObject)
    }
    $servers = $config.mcpServers
    if ($servers.PSObject.Properties[$ServerName]) { $servers.PSObject.Properties.Remove($ServerName) }
    $servers | Add-Member -NotePropertyName $ServerName -NotePropertyValue ([pscustomobject]$server)
    [void][IO.Directory]::CreateDirectory((Split-Path -Parent $configPath))
    [IO.File]::WriteAllText($configPath, ($config | ConvertTo-Json -Depth 64), $Utf8)
}

if ($env:OS -ne 'Windows_NT') { throw 'Villaro setup needs Windows.' }
$entries = Confirm-Payload
if ($ValidateOnly) {
    "All $($entries.Count) package checksums passed."
    return
}

$profileDir = [Environment]::GetFolderPath('UserProfile')
$localData = [Environment]::GetFolderPath('LocalApplicationData')
$roamingData = [Environment]::GetFolderPath('ApplicationData')
$connectorTarget = Join-Path $localData 'Villaro\AutoCAD2024'
$exe = Join-Path $connectorTarget 'VillaroAutoCAD.exe'
$skillTarget = Join-Path $profileDir ".claude\skills\$SkillName"
$backupRoot = Join-Path $localData ('Villaro\SetupBackups\claude-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))

Write-Host 'Setting up Villaro AutoCAD for Claude on this Windows account.'

# 1. Connector
$running = @(Get-Process -Name 'VillaroAutoCAD' -ErrorAction SilentlyContinue)
if ($running.Count) {
    throw 'VillaroAutoCAD.exe is running. Quit Claude and Codex, then run setup again.'
}
Backup-Item $connectorTarget $backupRoot 'connector'
[void][IO.Directory]::CreateDirectory($connectorTarget)
Copy-Item -Path (Join-Path $PluginRoot 'connector\AutoCAD2024\*') -Destination $connectorTarget -Force
Unblock-File -LiteralPath $exe -ErrorAction SilentlyContinue
Write-Host "  Connector: $exe"

# 2. Skill for Claude Code
Backup-Item $skillTarget $backupRoot 'skill'
if (Test-Path -LiteralPath $skillTarget) { Remove-Item -LiteralPath $skillTarget -Recurse -Force }
[void][IO.Directory]::CreateDirectory((Split-Path -Parent $skillTarget))
Copy-Item -LiteralPath (Join-Path $PluginRoot "skills\$SkillName") -Destination $skillTarget -Recurse
Get-ChildItem -LiteralPath $skillTarget -Recurse -File | Unblock-File -ErrorAction SilentlyContinue
foreach ($entry in $entries) {
    if (!$entry.Name.StartsWith("skills/$SkillName/")) { continue }
    $file = Join-Path $skillTarget $entry.Name.Substring("skills/$SkillName/".Length)
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $entry.Value) {
        throw "Could not verify the installed file: $file"
    }
}
Write-Host "  Skill: $skillTarget"

# 3. MCP registration for Claude Code (user scope)
if (!$SkipClaudeCode) {
    $claude = Get-Command claude -ErrorAction SilentlyContinue
    if ($claude) {
        $ErrorActionPreference = 'Continue'
        & $claude.Source mcp remove $ServerName --scope user *> $null
        & $claude.Source mcp add $ServerName --scope user -- $exe
        $code = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        if ($code -ne 0) { throw 'claude mcp add failed. Read the message above.' }
        Write-Host '  Registered villaro-autocad in Claude Code (user scope).'
    } else {
        $claudeJson = Join-Path $profileDir '.claude.json'
        try {
            Backup-Item $claudeJson $backupRoot 'claude.json'
            Set-McpServer $claudeJson @{ type = 'stdio'; command = $exe; args = @(); env = @{} }
            Write-Host "  Registered villaro-autocad in $claudeJson."
        } catch {
            Write-Warning "Could not update $claudeJson ($($_.Exception.Message))"
            Write-Warning "After installing Claude Code, run: claude mcp add $ServerName --scope user -- `"$exe`""
        }
    }
}

# 4. MCP registration for the Claude desktop app (normal and Microsoft Store installs)
if (!$SkipClaudeDesktop) {
    $configs = @(Join-Path $roamingData 'Claude\claude_desktop_config.json')
    $packages = Join-Path $localData 'Packages'
    if (Test-Path -LiteralPath $packages) {
        Get-ChildItem -LiteralPath $packages -Directory -Filter 'Claude_*' -ErrorAction SilentlyContinue | ForEach-Object {
            $configs += Join-Path $_.FullName 'LocalCache\Roaming\Claude\claude_desktop_config.json'
        }
    }
    $i = 0
    foreach ($config in $configs) {
        $i++
        if ($i -gt 1 -and !(Test-Path -LiteralPath (Split-Path -Parent $config))) { continue }
        Backup-Item $config $backupRoot "claude_desktop_config-$i.json"
        Set-McpServer $config @{ command = $exe; args = @() }
        Write-Host "  Registered villaro-autocad in $config"
    }
}

# 5. Skill ZIP for upload in Claude Settings > Capabilities > Skills
$desktop = [Environment]::GetFolderPath('Desktop')
$zip = Join-Path $desktop "$SkillName-skill.zip"
if (Test-Path -LiteralPath $zip) { Remove-Item -LiteralPath $zip -Force }
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::Open($zip, 'Create')
try {
    $base = (Get-Item -LiteralPath $skillTarget).FullName.TrimEnd('\') + '\'
    Get-ChildItem -LiteralPath $skillTarget -Recurse -File | ForEach-Object {
        # Forward slashes keep the ZIP readable outside Windows.
        $name = "$SkillName/" + $_.FullName.Substring($base.Length).Replace('\', '/')
        [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $_.FullName, $name)
    }
} finally { $archive.Dispose() }
Write-Host "  Skill ZIP for the desktop chat: $zip"

Write-Host ''
Write-Host 'Done. Backups (if any) are in:' $backupRoot
Write-Host 'Next: open AutoCAD 2024 with a drawing, restart Claude, and ask:'
Write-Host '  "Use /villaro-autocad-2d and tell me which drawing is active in AutoCAD."'
