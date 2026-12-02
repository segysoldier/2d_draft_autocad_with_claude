# Windows PowerShell 5.1. Opens or activates one saved DWG in desktop AutoCAD 2024.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$DrawingPath,
    [switch]$VerifyOnly
)

$ErrorActionPreference = 'Stop'
$file = Get-Item -LiteralPath $DrawingPath
if ($file.PSIsContainer -or $file.Extension -ine '.dwg') {
    throw 'Select a saved DWG file.'
}
$path = $file.FullName

# AutoCAD Visible alone can be true for a window outside the user's input desktop.
if (-not ('VillaroDesktop' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;

public static class VillaroDesktop {
    private delegate bool EachWindow(IntPtr window, IntPtr data);
    [DllImport("user32.dll")] private static extern IntPtr OpenInputDesktop(uint flags, bool inherit, uint access);
    [DllImport("user32.dll")] private static extern bool CloseDesktop(IntPtr desktop);
    [DllImport("user32.dll")] private static extern bool EnumDesktopWindows(IntPtr desktop, EachWindow callback, IntPtr data);
    [DllImport("user32.dll")] private static extern bool IsWindowVisible(IntPtr window);
    [DllImport("user32.dll")] private static extern bool IsIconic(IntPtr window);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] private static extern int GetWindowText(IntPtr window, StringBuilder title, int capacity);
    [DllImport("user32.dll")] private static extern uint GetWindowThreadProcessId(IntPtr window, out uint processId);
    [DllImport("dwmapi.dll")] private static extern int DwmGetWindowAttribute(IntPtr window, uint attribute, out int value, int size);

    public static string WindowTitle(long handle) {
        var window = new IntPtr(handle);
        if (IsIconic(window)) return String.Empty;
        var title = new StringBuilder(1024);
        GetWindowText(window, title, title.Capacity);
        return title.ToString();
    }

    public static long[] AutoCadWindows() {
        var windows = new List<long>();
        var processIds = new HashSet<uint>();
        foreach (var process in Process.GetProcessesByName("acad")) {
            using (process) processIds.Add((uint)process.Id);
        }
        var desktop = OpenInputDesktop(0, false, 1); // DESKTOP_READOBJECTS
        if (desktop == IntPtr.Zero) throw new InvalidOperationException("Cannot inspect the interactive desktop.");
        try {
            bool enumerated = EnumDesktopWindows(desktop, (window, data) => {
                uint processId;
                GetWindowThreadProcessId(window, out processId);
                if (!processIds.Contains(processId) || !IsWindowVisible(window)) return true;
                int cloaked;
                if (DwmGetWindowAttribute(window, 14, out cloaked, sizeof(int)) != 0 || cloaked == 0)
                    windows.Add(window.ToInt64());
                return true;
            }, IntPtr.Zero);
            if (!enumerated) throw new InvalidOperationException("Cannot list windows on the interactive desktop.");
            return windows.ToArray();
        } finally { CloseDesktop(desktop); }
    }
}
'@
}

function Get-RunningAutoCad {
    try {
        [Runtime.InteropServices.Marshal]::GetActiveObject('AutoCAD.Application.24.3')
    } catch {
        if ($_.Exception.GetBaseException().HResult -ne -2147221021) { throw }
        # MK_E_UNAVAILABLE: the application has not registered in this session.
    }
}

function Test-ActiveWorkingDrawing($cad) {
    if ($null -eq $cad -or !$cad.Visible -or $cad.WindowState -eq 2) { return $false }
    if ([VillaroDesktop]::AutoCadWindows() -notcontains [long]$cad.HWND) { return $false }
    if ($cad.Documents.Count -eq 0) { return $false }
    $active = $cad.ActiveDocument
    if ($null -eq $active -or $active.FullName -ine $path) { return $false }
    if ($active.ReadOnly) { throw "AutoCAD opened this DWG read-only: $path" }
    return $true
}

function Get-DesktopDrawingCandidate {
    # Only the main AutoCAD title identifies its active tab. A child tab title does not.
    $name = [regex]::Escape($file.Name)
    $pattern = '^Autodesk AutoCAD(?: [^\[]+)? - \[' + $name + '\*?\]$'
    $matching = @([VillaroDesktop]::AutoCadWindows() | Where-Object {
        [VillaroDesktop]::WindowTitle($_) -match $pattern
    })
    if ($matching.Count -eq 1) {
        [pscustomobject]@{ Drawing = $path; DesktopVerified = $false; DesktopTitleMatches = $true; Editable = $null }
    }
}

function Open-FromInteractiveExplorer {
    $shell = New-Object -ComObject Shell.Application
    $windows = $shell.Windows()
    $desktopWindow = 0
    # SWC_DESKTOP (8), SWFO_NEEDDISPATCH (1): execute in the user's Explorer process.
    $desktop = $windows.FindWindowSW(0, 0, 8, [ref]$desktopWindow, 1)
    if ($null -eq $desktop) { throw 'The interactive Windows Explorer shell is unavailable.' }
    $desktop.Document.Application.ShellExecute($path, '', $file.DirectoryName, 'open', 1)
}

$cad = Get-RunningAutoCad
if (Test-ActiveWorkingDrawing $cad) {
    [pscustomobject]@{ Drawing = $path; DesktopVerified = $true; Editable = $true }
    return
}
if ($VerifyOnly) {
    $candidate = Get-DesktopDrawingCandidate
    if ($candidate) { $candidate; return }
    throw "The exact editable DWG is not active on the interactive desktop: $path"
}

$desktopWindows = [VillaroDesktop]::AutoCadWindows()
$canUseDesktopCad = $null -ne $cad -and $desktopWindows -contains [long]$cad.HWND
if ($canUseDesktopCad) {
    if (!$cad.GetAcadState().IsQuiescent) { throw 'AutoCAD has an active command or dialog. Finish it before retrying.' }
    $doc = $null
    foreach ($candidate in $cad.Documents) {
        if ($candidate.FullName -ieq $path) { $doc = $candidate; break }
    }
    if ($null -eq $doc) { $doc = $cad.Documents.Open($path, $false) }
    if ($doc.ReadOnly) { throw "AutoCAD opened this DWG read-only: $path" }
    if ($cad.ActiveDocument.FullName -ine $path) { $doc.Activate() }
    if ($cad.WindowState -eq 2) { $cad.WindowState = 1 }
} else {
    Open-FromInteractiveExplorer
}

# Only check status after the one open request. A cold AutoCAD start can take longer.
$startupWaitSeconds = if ($desktopWindows.Length -gt 0) { 5 } else { 30 }
$clock = [Diagnostics.Stopwatch]::StartNew()
do {
    try {
        if (!$canUseDesktopCad) { $cad = Get-RunningAutoCad }
        if (Test-ActiveWorkingDrawing $cad) {
            [pscustomobject]@{ Drawing = $path; DesktopVerified = $true; Editable = $true }
            return
        }
        $candidate = Get-DesktopDrawingCandidate
        if ($candidate) { $candidate; return }
    } catch {
        # Retry only calls rejected while AutoCAD is starting or changing documents.
        if ($_.Exception.GetBaseException().HResult -notin @(-2147418111, -2147417846)) { throw }
    }
    if ($clock.Elapsed.TotalSeconds -ge $startupWaitSeconds) { break }
    Start-Sleep -Seconds 1
} while ($clock.Elapsed.TotalSeconds -lt $startupWaitSeconds)
if (!$canUseDesktopCad) {
    # Explorer accepted the exact path, but an independent connector check is still needed.
    [pscustomobject]@{ Drawing = $path; OpenRequested = $true; DesktopVerified = $false; Editable = $null }
    return
}
throw "The DWG is saved, but its editable desktop tab could not be verified: $path"
