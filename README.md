# Windows Registry Tools

A collection of PowerShell scripts for safely managing Windows Registry keys and values.

## Overview

This toolkit provides PowerShell scripts to add, modify, and remove Windows Registry keys with built-in safety features including:

- Administrator privilege verification
- Confirmation prompts before making changes
- Protected path warnings
- Input validation
- WhatIf support for testing
- Detailed logging and error handling

## Scripts

### Add-RegistryKey.ps1

Creates or updates registry keys and values with specified parameters.

**Features:**
- Creates registry paths automatically with `-Force` parameter
- Supports all standard registry value types
- Validates registry path format
- Displays current and new values
- Interactive confirmation prompts

**Parameters:**
- `RegistryPath` (Required): Full registry path (e.g., "HKLM:\Software\MyApp")
- `Name` (Required): Name of the registry value
- `Value` (Required): Value to set
- `PropertyType` (Optional): Type of value (String, DWord, Binary, etc.) - Default: String
- `Force` (Optional): Create registry path if it doesn't exist
- `WhatIf` (Optional): Preview changes without executing

**Examples:**
```powershell
# Create a string value
.\Add-RegistryKey.ps1 -RegistryPath "HKCU:\Software\MyApp" -Name "AppName" -Value "MyApplication"

# Create a DWORD value with path creation
.\Add-RegistryKey.ps1 -RegistryPath "HKLM:\Software\MyCompany\MyApp" -Name "Version" -Value 100 -PropertyType DWord -Force

# Preview changes without executing
.\Add-RegistryKey.ps1 -RegistryPath "HKCU:\Software\Test" -Name "TestValue" -Value "Test" -WhatIf
```

### Remove-RegistryKey.ps1

Safely removes registry keys or individual values with confirmation and safety checks.

**Features:**
- Remove individual values or entire keys
- Recursive deletion support for keys with subkeys
- Protected path detection and warnings
- Enhanced confirmation for critical operations
- WhatIf support for safe testing

**Parameters:**
- `RegistryPath` (Required): Full registry path
- `Name` (Optional): Name of specific value to remove (omit to remove entire key)
- `Recurse` (Optional): Remove key and all subkeys recursively
- `WhatIf` (Optional): Preview deletions without executing

**Examples:**
```powershell
# Remove a specific registry value
.\Remove-RegistryKey.ps1 -RegistryPath "HKCU:\Software\MyApp" -Name "OldSetting"

# Remove an entire registry key
.\Remove-RegistryKey.ps1 -RegistryPath "HKCU:\Software\MyApp\TempSettings"

# Remove a key and all subkeys recursively
.\Remove-RegistryKey.ps1 -RegistryPath "HKCU:\Software\MyApp\Cache" -Recurse

# Preview what would be deleted
.\Remove-RegistryKey.ps1 -RegistryPath "HKCU:\Software\MyApp" -WhatIf
```

## Safety Features

### Administrator Privileges
Scripts automatically check for administrator privileges when modifying HKLM (Local Machine) hives.

### Confirmation Prompts
All scripts require explicit user confirmation before making changes. Protected system paths require typing "DELETE" in capitals.

### WhatIf Support
Use the `-WhatIf` parameter to preview changes without executing them:
```powershell
.\Add-RegistryKey.ps1 -RegistryPath "HKLM:\Software\Test" -Name "Test" -Value "1" -WhatIf
```

### Protected Path Detection
The removal script warns when attempting to modify critical system registry paths such as:
- Windows startup locations
- System services
- Session Manager settings

## Registry Path Format

Registry paths must use PowerShell drive notation:

- `HKLM:` - HKEY_LOCAL_MACHINE
- `HKCU:` - HKEY_CURRENT_USER
- `HKCR:` - HKEY_CLASSES_ROOT
- `HKU:` - HKEY_USERS
- `HKCC:` - HKEY_CURRENT_CONFIG

**Example:** `HKLM:\Software\MyCompany\MyApp`

## Registry Value Types

Supported value types for `Add-RegistryKey.ps1`:

| Type | Description | Example |
|------|-------------|---------|
| String | Text string | "MyValue" |
| ExpandString | Expandable string with environment variables | "%TEMP%\myfile.txt" |
| Binary | Binary data | 0x01,0x02,0x03 |
| DWord | 32-bit integer | 1234 |
| QWord | 64-bit integer | 1234567890 |
| MultiString | Array of strings | "Value1","Value2" |

## Prerequisites

- Windows PowerShell 5.1 or later
- PowerShell 7+ (PowerShell Core) also supported
- Administrator privileges (for HKLM modifications)

## Installation

1. Download the scripts to a directory on your system
2. Unblock the files if downloaded from the internet:
   ```powershell
   Get-ChildItem -Path ".\Windows-Registry-Tools" -Filter "*.ps1" | Unblock-File
   ```
3. Ensure your execution policy allows running scripts:
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

## Best Practices

### 1. Always Create a Backup
Before making registry changes, create a backup:
```powershell
# Export a registry key
reg export "HKLM\Software\MyApp" "C:\Backup\MyApp-backup.reg"
```

### 2. Use WhatIf First
Test your commands with `-WhatIf` before executing:
```powershell
.\Add-RegistryKey.ps1 -RegistryPath "HKLM:\Software\Test" -Name "Value" -Value "123" -WhatIf
```

### 3. Test in HKCU First
When possible, test registry operations in HKEY_CURRENT_USER before applying to HKEY_LOCAL_MACHINE:
```powershell
# Test in current user hive
.\Add-RegistryKey.ps1 -RegistryPath "HKCU:\Software\MyApp" -Name "Setting" -Value "Test"
```

### 4. Use Verbose Output
Enable verbose logging to see detailed operations:
```powershell
.\Add-RegistryKey.ps1 -RegistryPath "HKLM:\Software\MyApp" -Name "Test" -Value "1" -Verbose
```

### 5. Document Changes
Keep a log of registry modifications made to your system.

## Warnings

**CRITICAL WARNINGS:**

- Incorrect registry modifications can render Windows unbootable
- Always have a system restore point or backup before modifying the registry
- Be especially careful with HKEY_LOCAL_MACHINE modifications
- Never delete registry keys unless you understand their purpose
- Protected system paths may cause Windows to malfunction if modified incorrectly

**Recommended Actions Before Registry Modification:**
1. Create a System Restore Point
2. Export the registry key you plan to modify
3. Document what you're changing and why
4. Test with `-WhatIf` first
5. Have a recovery plan ready

## Troubleshooting

### Access Denied Errors
**Problem:** "Access to the registry key is denied"
**Solution:** Run PowerShell as Administrator

### Path Not Found
**Problem:** "Cannot find path"
**Solution:** Use the `-Force` parameter to create the path, or verify the parent key exists

### Invalid Value Type
**Problem:** "Cannot convert value"
**Solution:** Ensure the value matches the PropertyType (e.g., use integer for DWord)

## Examples

### Common Use Cases

#### Disable a Protocol (like SSL 3.0)
```powershell
# Create and disable SSL 3.0 Server
.\Add-RegistryKey.ps1 `
    -RegistryPath "HKLM:\System\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\SSL 3.0\Server" `
    -Name "Enabled" `
    -Value 0 `
    -PropertyType DWord `
    -Force
```

#### Set Application Preference
```powershell
# Set user preference
.\Add-RegistryKey.ps1 `
    -RegistryPath "HKCU:\Software\MyCompany\MyApp\Settings" `
    -Name "Theme" `
    -Value "Dark" `
    -Force
```

#### Clean Up Old Settings
```powershell
# Remove obsolete configuration
.\Remove-RegistryKey.ps1 `
    -RegistryPath "HKCU:\Software\MyCompany\MyApp\Cache" `
    -Recurse
```

## Contributing

Contributions are welcome! When contributing:
- Follow existing code style and patterns
- Add appropriate error handling
- Include help documentation
- Test thoroughly on different Windows versions

## License

This project is provided as-is for educational and administrative purposes.

## Disclaimer

**USE AT YOUR OWN RISK**

These scripts modify the Windows Registry, which can cause system instability or failure if used incorrectly. The authors and contributors assume no responsibility for any damage caused by the use of these tools. Always:

- Create backups before making changes
- Test in a non-production environment first
- Understand what changes you are making
- Have a recovery plan ready

## Version History

### Version 1.0.0
- Initial release
- Add-RegistryKey.ps1: Create and modify registry values
- Remove-RegistryKey.ps1: Safely remove registry keys and values
- Comprehensive safety features and validation
- Full documentation and examples

## Support

For issues, questions, or suggestions:
- Review the documentation carefully
- Check the examples for similar use cases
- Test with `-WhatIf` parameter first
- Verify you have appropriate permissions

## Additional Resources

- [Microsoft Registry Documentation](https://docs.microsoft.com/en-us/windows/win32/sysinfo/registry)
- [PowerShell Registry Provider](https://docs.microsoft.com/en-us/powershell/scripting/samples/working-with-registry-keys)
- [Windows Registry Best Practices](https://docs.microsoft.com/en-us/windows/win32/sysinfo/registry-best-practices)
