# Copyright 2026 Ivan Kniazkov
# Distributed under the MIT license. See LICENSE.txt.
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$zip = Join-Path $root 'build/goat-ide-windows-x86_64.zip'
$work = Join-Path ([System.IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
$portable = Join-Path $work 'Goat IDE portable'
$process = $null
try {
    [System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $portable)
    $targetExe = Get-FileHash -LiteralPath (Join-Path $root 'target/goat-ide.exe')
    $archiveExe = Get-FileHash -LiteralPath (Join-Path $portable 'goat-ide.exe')
    if ($targetExe.Hash -ne $archiveExe.Hash) { throw 'ZIP and target executables differ' }
    foreach ($file in @('goat-ide.exe', 'LICENSE.txt', 'share/licenses/gtk4/COPYING',
                        'share/licenses/runtime-packages.txt',
                        'share/icons/Adwaita/index.theme', 'share/icons/hicolor/index.theme',
                        'share/glib-2.0/schemas/gschemas.compiled')) {
        if (!(Test-Path -LiteralPath (Join-Path $portable $file) -PathType Leaf)) {
            throw "Missing from the portable archive: $file"
        }
    }
    $cache = Get-Item "$portable/lib/gdk-pixbuf-2.0/*/loaders.cache"
    $modules = Get-Content $cache.FullName | Where-Object { $_ -match '\.dll"$' }
    if ($modules.Count -lt 2) { throw 'Missing icon loaders' }
    foreach ($line in $modules) {
        $path = $line.Trim('"').Replace('\\', '\')
        if ([System.IO.Path]::IsPathRooted($path) -or !(Test-Path -LiteralPath (Join-Path $portable $path))) {
            throw "Invalid loader in portable cache: $path"
        }
    }

    # Keep the runner's environment intact. Only the IDE uses the isolated PATH.
    $start = [System.Diagnostics.ProcessStartInfo]::new((Join-Path $portable 'goat-ide.exe'))
    $start.UseShellExecute = $false
    $start.WorkingDirectory = $work
    $start.EnvironmentVariables.Clear()
    foreach ($name in 'SystemRoot', 'WINDIR', 'USERPROFILE', 'LOCALAPPDATA', 'APPDATA', 'TEMP', 'TMP') {
        $start.EnvironmentVariables[$name] = [Environment]::GetEnvironmentVariable($name)
    }
    $start.EnvironmentVariables['PATH'] = "$env:SystemRoot\System32;$env:SystemRoot"
    $process = [System.Diagnostics.Process]::Start($start)
    $deadline = [DateTime]::UtcNow.AddSeconds(30)
    do {
        if ($process.WaitForExit(200)) { throw "Early exit: $($process.ExitCode)" }
        $process.Refresh()
        if ([DateTime]::UtcNow -gt $deadline) { throw 'Goat IDE window did not appear' }
    } until ($process.MainWindowTitle -eq 'Goat IDE')

    foreach ($name in 'libgtk-4-1.dll', 'libglib-2.0-0.dll', 'libgio-2.0-0.dll') {
        $module = $process.Modules | Where-Object ModuleName -eq $name
        if ($module.FileName -ne (Join-Path $portable $name)) { throw "Non-local library: $name" }
    }
    if (!$process.CloseMainWindow() -or !$process.WaitForExit(10000) -or $process.ExitCode -ne 0) {
        throw 'Goat IDE did not close normally'
    }
    Write-Host "Portable launch and close passed, archive size $((Get-Item $zip).Length) bytes."
} finally {
    if ($process) {
        if (!$process.HasExited) { $process.Kill(); $process.WaitForExit() }
        $process.Dispose()
    }
    if (Test-Path -LiteralPath $work) { Remove-Item -Recurse -Force -LiteralPath $work }
}
