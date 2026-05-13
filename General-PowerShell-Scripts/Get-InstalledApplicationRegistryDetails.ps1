<#
===============================================================================
Script Name : Get-InstalledApplicationRegistryDetails.ps1
Author      : Sethu Kumar B

Purpose     :
This PowerShell script checks whether a specific application is installed
on a Windows device by searching all common uninstall registry locations.

If the application is found, the script displays:
    - Full Registry Path
    - Application Name
    - Version Information
    - Publisher Details
    - Install Information
    - Uninstall String
    - Additional Registry Values (if present)

Registry Locations Checked:
    - HKLM 64-bit Uninstall Registry
    - HKLM 32-bit (WOW6432Node) Uninstall Registry
    - HKCU Current User Uninstall Registry

Use Cases:
    - Validate if an application is installed
    - Troubleshoot software installations
    - Identify uninstall command for Intune/SCCM removal
    - Verify x86/x64 application presence
    - Collect registry details for packaging activities
    - Application inventory validation

How To Use:
    1. Update the $AppName variable below
    2. Run the script in PowerShell
    3. Review the output for installed application details

Example:
    $AppName = "IBM System i Access for Windows V6R1M0"

Output:
    - Application Found / Not Found
    - Full Registry Path
    - Registry Values available for the application

Notes:
    - Script is Read-Only
    - No changes are made to the device
    - Works for both x86 and x64 applications

===============================================================================
#>

# Application Name To Search
$AppName = "Google chrome"

# Registry Paths To Check
$RegistryPaths = @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall",
    "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall",
    "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall"
)

# Registry Properties To Display
$RequiredProperties = @(
    "(Default)",
    "AuthorizedCDFPrefix",
    "Comments",
    "Contact",
    "DisplayName",
    "DisplayVersion",
    "EstimatedSize",
    "HelpLink",
    "HelpTelephone",
    "InstallDate",
    "InstallLocation",
    "InstallSource",
    "Language",
    "ModifyPath",
    "Publisher",
    "Readme",
    "Size",
    "UninstallString",
    "URLInfoAbout",
    "URLUpdateInfo",
    "Version",
    "VersionMajor",
    "VersionMinor",
    "WindowsInstaller"
)

$AppFound = $false

foreach ($BasePath in $RegistryPaths) {

    $SubKeys = Get-ChildItem -Path $BasePath -ErrorAction SilentlyContinue

    foreach ($SubKey in $SubKeys) {

        $AppDetails = Get-ItemProperty -Path $SubKey.PSPath -ErrorAction SilentlyContinue

        if ($AppDetails.DisplayName -like "*$AppName*") {

            $AppFound = $true

            Write-Host ""
            Write-Host "==================================================" -ForegroundColor Yellow
            Write-Host "Application Found" -ForegroundColor Green
            Write-Host "==================================================" -ForegroundColor Yellow
            Write-Host "Registry Path: $($SubKey.Name)" -ForegroundColor Cyan
            Write-Host ""

            foreach ($Property in $RequiredProperties) {

                if ($Property -eq "(Default)") {

                    $DefaultValue = (Get-Item -Path $SubKey.PSPath).GetValue("")

                    if ($null -ne $DefaultValue -and $DefaultValue -ne "") {
                        Write-Host "(Default): $DefaultValue"
                    }
                }
                elseif ($AppDetails.PSObject.Properties.Name -contains $Property) {

                    $Value = $AppDetails.$Property

                    if ($null -ne $Value -and $Value -ne "") {
                        Write-Host "$Property : $Value"
                    }
                }
            }

            Write-Host ""
        }
    }
}

if (-not $AppFound) {

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Yellow
    Write-Host "Application NOT Found" -ForegroundColor Red
    Write-Host "==================================================" -ForegroundColor Yellow
}