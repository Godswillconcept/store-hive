# fix-defender.ps1
# Requires Administrator privileges to add Firewall rules

$RuleName = "Store-Hive-Server-Dev"
$Port = 3021
$NodePath = (Get-Command node).Source

# Check for Administrator privileges
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "❌  ERROR: This script MUST be run as an Administrator!" -ForegroundColor Red
    Write-Host "Please right-click your terminal and select 'Run as Administrator'." -ForegroundColor Yellow
    Exit
}

Write-Host "🛡️  Setting up Windows Firewall rules for Store-Hive Dev..." -ForegroundColor Cyan

# 1. Allow Port 3021
try {
    if (Get-NetFirewallRule -DisplayName $RuleName -ErrorAction SilentlyContinue) {
        Write-Host "⚠️ Rule '$RuleName' already exists. Updating..." -ForegroundColor Yellow
        Remove-NetFirewallRule -DisplayName $RuleName
    }
    New-NetFirewallRule -DisplayName $RuleName -Direction Inbound -LocalPort $Port -Protocol TCP -Action Allow -Profile Private, Public -ErrorAction Stop
    Write-Host "✅ Port $Port Allowed Inbound." -ForegroundColor Green
} catch {
    Write-Host "❌ Failed to add rule for Port ${Port}: $($_.Exception.Message)" -ForegroundColor Red
}

# 2. Allow Node.js specifically
if ($NodePath) {
    $NodeRuleName = "Store-Hive-Node-JS"
    try {
        if (Get-NetFirewallRule -DisplayName $NodeRuleName -ErrorAction SilentlyContinue) {
            Remove-NetFirewallRule -DisplayName $NodeRuleName
        }
        New-NetFirewallRule -DisplayName $NodeRuleName -Direction Inbound -Program $NodePath -Action Allow -Profile Private, Public -ErrorAction Stop
        Write-Host "✅ Node.js ($NodePath) Allowed through Firewall." -ForegroundColor Green
    } catch {
        Write-Host "❌ Failed to add rule for Node.js: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`n🚀  Firewall optimization complete for Store-Hive!" -ForegroundColor Cyan
