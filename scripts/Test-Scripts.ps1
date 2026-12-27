#Requires -Version 5.1
<#
.SYNOPSIS
Parses every PowerShell script in the repository with the PowerShell 5.1 parser.

.DESCRIPTION
Catches syntax errors in scripts that are not executed by the normal lint or
package steps. Returns a non-zero exit code on any parse error.
#>
[CmdletBinding()]
param(
    [string]$RepoRoot = ''
)

$ErrorActionPreference = 'Stop'
if (-not $RepoRoot) { $RepoRoot = Split-Path -Parent $PSScriptRoot }
$RepoRoot = [System.IO.Path]::GetFullPath($RepoRoot).TrimEnd('\', '/')
$scriptsRoot = Join-Path $RepoRoot 'scripts'
if (-not (Test-Path -LiteralPath $scriptsRoot)) { throw "Scripts folder not found: $scriptsRoot" }
$files = @(Get-ChildItem -LiteralPath $scriptsRoot -Filter '*.ps1' -File | Sort-Object Name)
if ($files.Count -eq 0) { throw 'No PowerShell scripts found.' }
$failed = 0
foreach ($file in $files) {
    $tokens = $null
    $parseErrors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$parseErrors)
    if ($parseErrors -and $parseErrors.Count -gt 0) {
        $failed++
        foreach ($err in $parseErrors) {
            Write-Host ("ERROR {0}:{1}:{2}: {3}" -f $file.Name, $err.Extent.StartLineNumber, $err.Extent.StartColumnNumber, $err.Message) -ForegroundColor Red
        }
    }
}
if ($failed -gt 0) {
    Write-Host ("Script parse failed for {0} of {1} files." -f $failed, $files.Count) -ForegroundColor Red
    exit 1
}
Write-Host ("Parsed {0} PowerShell scripts successfully." -f $files.Count) -ForegroundColor Green
exit 0
