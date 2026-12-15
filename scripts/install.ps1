# Pasang skill dan rules Saasten ke Cursor atau Claude Code (Windows PowerShell).
#
# Pemakaian:
#   .\scripts\install.ps1 -User                       # Cursor: $HOME\.cursor\skills
#   .\scripts\install.ps1 -Project C:\path\project    # Cursor: .cursor\skills + .cursor\rules
#   .\scripts\install.ps1 -ClaudeUser                 # Claude Code: $HOME\.claude\skills
#   .\scripts\install.ps1 -ClaudeProject C:\path\project  # Claude Code: .claude\skills + .claude\rules

param(
    [switch]$User,
    [string]$Project,
    [switch]$ClaudeUser,
    [string]$ClaudeProject
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$src = Join-Path $root "skills"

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
    Write-Host "Catatan: rules project tidak dipasang di level user. Pakai -Project untuk memasang rules ke repo."
} elseif ($Project) {
    Copy-Skills (Join-Path $Project ".cursor\skills")
    $rulesDest = Join-Path $Project ".cursor\rules"
    New-Item -ItemType Directory -Force -Path $rulesDest | Out-Null
    Get-ChildItem (Join-Path $root "rules") -Filter *.mdc | ForEach-Object {
        Copy-Item -Force $_.FullName $rulesDest
        Write-Host "  + $($_.Name) -> $rulesDest"
    }
} elseif ($ClaudeUser) {
    Copy-Skills (Join-Path $HOME ".claude\skills")
    Write-Host "Selesai. Di Claude Code ketik / untuk melihat skill; jika belum muncul jalankan /reload-skills."
    exit 0
} elseif ($ClaudeProject) {
    Copy-Skills (Join-Path $ClaudeProject ".claude\skills")
    $rulesDest = Join-Path $ClaudeProject ".claude\rules"
    New-Item -ItemType Directory -Force -Path $rulesDest | Out-Null
    Get-ChildItem (Join-Path $root "claude-rules") -Filter *.md | ForEach-Object {
        Copy-Item -Force $_.FullName $rulesDest
        Write-Host "  + $($_.Name) -> $rulesDest"
    }
    Write-Host "Selesai. Di Claude Code ketik / untuk melihat skill; jika belum muncul jalankan /reload-skills."
    exit 0
} else {
    Write-Host "Pakai: .\scripts\install.ps1 -User | -Project <path> | -ClaudeUser | -ClaudeProject <path>"
    exit 1
}

Write-Host "Selesai. Restart Cursor, lalu cek Customize > Rules dan Customize > Skills, atau ketik /<nama-skill> di chat."
