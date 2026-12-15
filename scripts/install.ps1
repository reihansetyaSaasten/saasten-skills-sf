# Pasang skill Saasten ke Cursor (Windows PowerShell).
#
# Pemakaian:
#   .\scripts\install.ps1 -User                 # ke $HOME\.cursor\skills (semua repo di laptop ini)
#   .\scripts\install.ps1 -Project C:\path\repo # ke <repo>\.cursor\skills (satu repo, ikut di-commit untuk tim)

param(
    [switch]$User,
    [string]$Project
)

$ErrorActionPreference = "Stop"
$src = Join-Path (Split-Path -Parent $PSScriptRoot) "skills"

function Copy-Skills($dest) {
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    Get-ChildItem -Directory $src | ForEach-Object {
        $target = Join-Path $dest $_.Name
        if (Test-Path $target) { Remove-Item -Recurse -Force $target }
        Copy-Item -Recurse $_.FullName $target
        Write-Host "  + $($_.Name) -> $target"
    }
}

if ($User) {
    Copy-Skills (Join-Path $HOME ".cursor\skills")
} elseif ($Project) {
    Copy-Skills (Join-Path $Project ".cursor\skills")
} else {
    Write-Host "Pakai: .\scripts\install.ps1 -User | -Project <path>"
    exit 1
}

Write-Host "Selesai. Restart Cursor, lalu cek Settings > Rules (Agent Decides) atau ketik /<nama-skill> di chat."
