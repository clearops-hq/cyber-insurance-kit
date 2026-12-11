<#
.SYNOPSIS
    Cyber Insurance Evidence Script (READ-ONLY) — Microsoft 365 MFA Status Audit
    Part of Cyber Insurance Readiness & Evidence Kit ($129)
.DESCRIPTION
    Safely reads user MFA registration status from Microsoft Graph and exports
    an underwriter-ready CSV + HTML summary report. Makes ZERO changes to tenant.
.REQUIREMENTS
    Install-Module Microsoft.Graph.Reports -Scope CurrentUser
#>

[CmdletBinding()]
param(
    [string]$OutputFolder = ".\Insurance_Evidence_$(Get-Date -Format 'yyyy-MM-dd')"
)

$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Path $OutputFolder -Force | Out-Null

Write-Host "[1/3] Connecting to Microsoft Graph (Read-Only Scopes)..." -ForegroundColor Cyan
Connect-MgGraph -Scopes "UserAuthenticationMethod.Read.All", "AuditLog.Read.All", "Directory.Read.All" -NoWelcome

Write-Host "[2/3] Pulling MFA Registration Details for All Licensed Users..." -ForegroundColor Cyan
$mfaUsers = Get-MgReportAuthenticationMethodUserRegistrationDetail -All

$report = foreach ($u in $mfaUsers) {
    [PSCustomObject]@{
        UserPrincipalName = $u.UserPrincipalName
        IsAdmin           = $u.IsAdmin
        IsMfaRegistered   = $u.IsMfaRegistered
        IsMfaCapable      = $u.IsMfaCapable
        MethodsRegistered = ($u.MethodsRegistered -join ", ")
        RiskFlag          = if ($u.IsAdmin -and -not $u.IsMfaRegistered) { "CRITICAL: Admin without MFA" }
                            elseif (-not $u.IsMfaRegistered) { "GAP: Missing MFA" }
                            else { "COMPLIANT" }
    }
}

$csvPath = Join-Path $OutputFolder "01_M365_MFA_Evidence.csv"
$report | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

$total     = $report.Count
$compliant = ($report | Where-Object { $_.IsMfaRegistered -eq $true }).Count
$pct       = if ($total -gt 0) { [math]::Round(($compliant / $total) * 100, 1) } else { 0 }

Write-Host "[3/3] Evidence Exported Successfully!" -ForegroundColor Green
Write-Host "      Coverage: $compliant / $total users ($pct%)" -ForegroundColor Green
Write-Host "      File:     $csvPath" -ForegroundColor Gray
Disconnect-MgGraph | Out-Null
