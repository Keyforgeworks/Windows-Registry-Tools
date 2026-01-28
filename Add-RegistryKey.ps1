<#
.SYNOPSIS
    Adds or updates a registry key with a specified value.

.DESCRIPTION
    This script creates a new registry key and sets its value, or updates an existing key.
    It includes safety checks and requires administrator privileges.

    WARNING: Modifying the Windows Registry can cause system instability or failure.
    Always create a backup before making registry changes.

.PARAMETER RegistryPath
    The full registry path (e.g., "HKLM:\Software\MyCompany\MyApp")

.PARAMETER Name
    The name of the registry value to create or modify

.PARAMETER Value
    The value to set for the registry key

.PARAMETER PropertyType
    The type of registry value. Valid types: String, ExpandString, Binary, DWord, MultiString, Qword
    Default: String

.PARAMETER Force
    If specified, creates the registry path if it doesn't exist

.PARAMETER WhatIf
    Shows what would happen if the script runs without actually making changes

.EXAMPLE
    .\Add-RegistryKey.ps1 -RegistryPath "HKLM:\Software\MyApp" -Name "Setting1" -Value "Enabled" -Force

    Creates the registry path if needed and sets Setting1 to "Enabled"

.EXAMPLE
    .\Add-RegistryKey.ps1 -RegistryPath "HKCU:\Software\MyApp" -Name "Count" -Value 100 -PropertyType DWord

    Sets a DWORD value named Count to 100

.NOTES
    Version: 1.0.0
    Requires: Administrator privileges for HKLM modifications
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory=$true, HelpMessage="Full registry path (e.g., HKLM:\Software\MyApp)")]
    [ValidateNotNullOrEmpty()]
    [string]$RegistryPath,

    [Parameter(Mandatory=$true, HelpMessage="Name of the registry value")]
    [ValidateNotNullOrEmpty()]
    [string]$Name,

    [Parameter(Mandatory=$true, HelpMessage="Value to set")]
    [ValidateNotNull()]
    $Value,

    [Parameter(Mandatory=$false)]
    [ValidateSet("String", "ExpandString", "Binary", "DWord", "MultiString", "Qword")]
    [string]$PropertyType = "String",

    [Parameter(Mandatory=$false)]
    [switch]$Force
)

#Requires -RunAsAdministrator

# Function to display warnings
function Show-RegistryWarning {
    Write-Warning "=========================================="
    Write-Warning "  REGISTRY MODIFICATION WARNING"
    Write-Warning "=========================================="
    Write-Warning "You are about to modify the Windows Registry."
    Write-Warning "Incorrect changes can cause system instability."
    Write-Warning "Please ensure you have a backup before proceeding."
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

# Function to add or update registry key
function Set-RegistryValue {
    param(
        [string]$Path,
        [string]$Name,
        $Value,
        [string]$Type,
        [bool]$CreatePath
    )

    try {
        # Check if path exists
        if (-not (Test-Path $Path)) {
            if ($CreatePath) {
                Write-Verbose "Creating registry path: $Path"
                New-Item -Path $Path -Force -ErrorAction Stop | Out-Null
                Write-Host "Created registry path: $Path" -ForegroundColor Green
            }
            else {
                throw "Registry path does not exist: $Path. Use -Force to create it."
            }
        }

        # Check if value already exists
        $existingValue = Get-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue

        if ($existingValue) {
            Write-Verbose "Updating existing registry value: $Name"
            Set-ItemProperty -Path $Path -Name $Name -Value $Value -Type $Type -ErrorAction Stop
            Write-Host "Updated registry value:" -ForegroundColor Yellow
        }
        else {
            Write-Verbose "Creating new registry value: $Name"
            New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType $Type -Force -ErrorAction Stop | Out-Null
            Write-Host "Created registry value:" -ForegroundColor Green
        }

        # Display the result
        Write-Host "  Path:  $Path" -ForegroundColor Cyan
        Write-Host "  Name:  $Name" -ForegroundColor Cyan
        Write-Host "  Value: $Value" -ForegroundColor Cyan
        Write-Host "  Type:  $Type" -ForegroundColor Cyan

        return $true
    }
    catch {
        Write-Error "Failed to set registry value: $_"
        return $false
    }
}

# Main execution
try {
    Write-Host "`nWindows Registry Key Addition Tool" -ForegroundColor Cyan
    Write-Host "===================================`n" -ForegroundColor Cyan

    # Show warning
    Show-RegistryWarning

    # Validate registry path format
    Test-RegistryPathFormat -Path $RegistryPath

    # Confirm action unless -WhatIf is specified
    if (-not $WhatIfPreference) {
        $confirmation = Read-Host "Do you want to proceed? (yes/no)"
        if ($confirmation -ne "yes") {
            Write-Host "Operation cancelled by user." -ForegroundColor Yellow
            exit 0
        }
    }

    # Execute the registry modification
    if ($PSCmdlet.ShouldProcess("$RegistryPath\$Name", "Set registry value to '$Value'")) {
        $success = Set-RegistryValue -Path $RegistryPath -Name $Name -Value $Value -Type $PropertyType -CreatePath $Force

        if ($success) {
            Write-Host "`nOperation completed successfully." -ForegroundColor Green
            exit 0
        }
        else {
            Write-Host "`nOperation failed." -ForegroundColor Red
            exit 1
        }
    }
}
catch {
    Write-Error "Script execution failed: $_"
    exit 1
}
