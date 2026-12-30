# AskKey - runs one piece of PowerShell that the user has approved, and saves its
# output for Claude. Started (hidden) by AskKey.ahk, as the normal user.
param([string]$CodeFile, [string]$OutFile)
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
$akUtf8 = New-Object System.Text.UTF8Encoding($false)
try { [Console]::OutputEncoding = $akUtf8 } catch {}
$akItems = New-Object System.Collections.Generic.List[object]
$akStatus = 'ok'
try {
    $akCode = [IO.File]::ReadAllText($CodeFile, $akUtf8)
    & ([scriptblock]::Create($akCode)) *>&1 | ForEach-Object { $akItems.Add($_) }
    # Programs that merely write to stderr haven't necessarily failed.
    foreach ($akItem in $akItems) {
        if ($akItem -is [System.Management.Automation.ErrorRecord] -and $akItem.FullyQualifiedErrorId -notlike 'NativeCommandError*') { $akStatus = 'error' }
    }
} catch {
    $akStatus = 'error'
    $akItems.Add($_)
}
$akText = ($akItems | Out-String -Width 200).Trim()
if ($akText.Length -gt 6000) { $akText = $akText.Substring(0, 4000) + "`n[... shortened ...]`n" + $akText.Substring($akText.Length - 1900) }
[IO.File]::WriteAllText("$OutFile.tmp", "$akStatus`n$akText", $akUtf8)
Move-Item "$OutFile.tmp" $OutFile -Force
