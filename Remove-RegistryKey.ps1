<#
.SYNOPSIS
    Safely removes a registry key or value.

.DESCRIPTION
    This script removes a registry key (and all subkeys) or a specific registry value.
    It includes safety checks, confirmation prompts, and requires administrator privileges.

    WARNING: Modifying the Windows Registry can cause system instability or failure.
    Always create a backup before making registry changes.

.PARAMETER RegistryPath
    The full registry path (e.g., "HKLM:\Software\MyCompany\MyApp")

.PARAMETER Name
    The name of the registry value to remove. If not specified, removes the entire key.

.PARAMETER Recurse
    If specified, removes the key and all subkeys recursively

.PARAMETER WhatIf
    Shows what would happen if the script runs without actually making changes

.EXAMPLE
    .\Remove-RegistryKey.ps1 -RegistryPath "HKLM:\Software\MyApp" -Name "Setting1"

    Removes the registry value named "Setting1"

.EXAMPLE
    .\Remove-RegistryKey.ps1 -RegistryPath "HKCU:\Software\MyApp" -Recurse

    Removes the entire registry key and all subkeys

.EXAMPLE
    .\Remove-RegistryKey.ps1 -RegistryPath "HKLM:\Software\MyApp\Temp" -WhatIf

    Shows what would be removed without actually removing it

.NOTES
    Version: 1.0.0
    Requires: Administrator privileges for HKLM modifications
#>

[CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
param(
    [Parameter(Mandatory=$true, HelpMessage="Full registry path (e.g., HKLM:\Software\MyApp)")]
    [ValidateNotNullOrEmpty()]
    [string]$RegistryPath,

    [Parameter(Mandatory=$false, HelpMessage="Name of the registry value to remove (leave empty to remove entire key)")]
    [string]$Name,

    [Parameter(Mandatory=$false)]
    [switch]$Recurse
)

#Requires -RunAsAdministrator

# Function to display warnings
function Show-RegistryWarning {
    Write-Warning "=========================================="
    Write-Warning "  REGISTRY DELETION WARNING"
    Write-Warning "=========================================="
    Write-Warning "You are about to DELETE from the Windows Registry."
    Write-Warning "This operation CANNOT be undone easily."
    Write-Warning "Ensure you have a backup before proceeding."
    Write-Warning "=========================================="
    Write-Host ""
}

# Function to validate registry path format
function Test-RegistryPathFormat {
    param([string]$Path)

    $validRoots = @("HKLM:", "HKCU:", "HKCR:", "HKU:", "HKCC:")
    $isValid = $false

    foreach ($root in $validRoots) {
        if ($Path.StartsWith($root)) {
            $isValid = $true
            break
        }
    }

    if (-not $isValid) {
        throw "Invalid registry path format. Path must start with HKLM:, HKCU:, HKCR:, HKU:, or HKCC:"
    }
}

# Function to check for protected registry paths
function Test-ProtectedPath {
    param([string]$Path)

    $protectedPaths = @(
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
        "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion",
        "HKLM:\SYSTEM\CurrentControlSet\Services",
        "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager",
        "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
    )

    foreach ($protected in $protectedPaths) {
        if ($Path -eq $protected) {
            Write-Warning "WARNING: You are attempting to modify a protected system path: $protected"
            Write-Warning "This could cause serious system problems. Extra caution is advised."
            return $true
        }
    }

    return $false
}

# Function to remove registry value
function Remove-RegistryValue {
    param(
        [string]$Path,
        [string]$ValueName
    )

    try {
        if (-not (Test-Path $Path)) {
            Write-Warning "Registry path does not exist: $Path"
            return $false
        }

        $property = Get-ItemProperty -Path $Path -Name $ValueName -ErrorAction SilentlyContinue

        if (-not $property) {
            Write-Warning "Registry value does not exist: $ValueName at $Path"
            return $false
        }

        Remove-ItemProperty -Path $Path -Name $ValueName -ErrorAction Stop
        Write-Host "Successfully removed registry value:" -ForegroundColor Green
        Write-Host "  Path: $Path" -ForegroundColor Cyan
        Write-Host "  Name: $ValueName" -ForegroundColor Cyan

        return $true
    }
    catch {
        Write-Error "Failed to remove registry value: $_"
        return $false
    }
}

# Function to remove registry key
function Remove-RegistryKey {
    param(
        [string]$Path,
        [bool]$Recursive
    )

    try {
        if (-not (Test-Path $Path)) {
            Write-Warning "Registry path does not exist: $Path"
            return $false
        }

        # Count subkeys if recursive
        if ($Recursive) {
            $subKeys = Get-ChildItem -Path $Path -Recurse -ErrorAction SilentlyContinue
            $count = ($subKeys | Measure-Object).Count

            if ($count -gt 0) {
                Write-Warning "This will remove $count subkey(s) recursively."
            }
        }

        Remove-Item -Path $Path -Recurse:$Recursive -ErrorAction Stop
        Write-Host "Successfully removed registry key:" -ForegroundColor Green
        Write-Host "  Path: $Path" -ForegroundColor Cyan
        if ($Recursive) {
            Write-Host "  Mode: Recursive" -ForegroundColor Cyan
        }

        return $true
    }
    catch {
        Write-Error "Failed to remove registry key: $_"
        return $false
    }
}

# Main execution
try {
    Write-Host "`nWindows Registry Key Removal Tool" -ForegroundColor Cyan
    Write-Host "==================================`n" -ForegroundColor Cyan

    # Show warning
    Show-RegistryWarning

    # Validate registry path format
    Test-RegistryPathFormat -Path $RegistryPath

    # Check for protected paths
    $isProtected = Test-ProtectedPath -Path $RegistryPath

    # Display operation details
    Write-Host "Operation Details:" -ForegroundColor Yellow
    Write-Host "  Registry Path: $RegistryPath" -ForegroundColor White

    if ($Name) {
        Write-Host "  Target: Remove value '$Name'" -ForegroundColor White
    }
    else {
        Write-Host "  Target: Remove entire key" -ForegroundColor White
        if ($Recurse) {
            Write-Host "  Mode: Recursive (includes all subkeys)" -ForegroundColor Red
        }
    }
    Write-Host ""

    # Confirm action unless -WhatIf is specified
    if (-not $WhatIfPreference) {
        if ($isProtected) {
            $confirmation = Read-Host "This is a PROTECTED path. Type 'DELETE' (in capitals) to confirm"
            if ($confirmation -ne "DELETE") {
                Write-Host "Operation cancelled by user." -ForegroundColor Yellow
                exit 0
            }
        }
        else {
            $confirmation = Read-Host "Type 'yes' to proceed with deletion"
            if ($confirmation -ne "yes") {
                Write-Host "Operation cancelled by user." -ForegroundColor Yellow
                exit 0
            }
        }
    }

    # Execute the registry removal
    if ($Name) {
        # Remove specific value
        if ($PSCmdlet.ShouldProcess("$RegistryPath\$Name", "Remove registry value")) {
            $success = Remove-RegistryValue -Path $RegistryPath -ValueName $Name
        }
    }
    else {
        # Remove entire key
        if ($PSCmdlet.ShouldProcess($RegistryPath, "Remove registry key")) {
            $success = Remove-RegistryKey -Path $RegistryPath -Recursive $Recurse
        }
    }

    if ($success) {
        Write-Host "`nOperation completed successfully." -ForegroundColor Green
        exit 0
    }
    else {
        Write-Host "`nOperation failed or nothing to remove." -ForegroundColor Yellow
        exit 1
    }
}
catch {
    Write-Error "Script execution failed: $_"
    exit 1
}
