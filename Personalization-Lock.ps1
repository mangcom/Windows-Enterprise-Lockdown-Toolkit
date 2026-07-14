<#
======================================================================
 Windows Enterprise Lockdown Toolkit (WELT)
 Module : Personalization
 Version : 1.0.0
 Author : Pornchai + ChatGPT
======================================================================

Description
-----------
Enterprise PowerShell Toolkit สำหรับล็อกการตั้งค่า Personalization
ของ Windows 10 / Windows 11

Part 1
    - Configuration
    - Administrator Check
    - Logging
    - Registry Engine
    - GPUpdate
    - Restart Explorer
    - Menu Framework

======================================================================
#>

# ============================================================
# Configuration
# ============================================================

$Script:Version = "1.0.0"

$Script:LogFolder = ".\Logs"

$Script:BackupFolder = ".\Backup"

$Script:ScreenSaverTimeout = 600

$Script:RequirePassword = $true

$Script:RunGPUpdate = $true

$Script:RestartExplorerAfterApply = $true

# ============================================================
# Create Folder
# ============================================================

foreach($folder in @($LogFolder,$BackupFolder))
{
    if(!(Test-Path $folder))
    {
        New-Item -ItemType Directory -Path $folder | Out-Null
    }
}

# ============================================================
# Log File
# ============================================================

$Script:LogFile = Join-Path `
    $LogFolder `
    ("Personalization_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".log")

# ============================================================
# Logger
# ============================================================

function Write-WELTLog
{
    param(

        [string]$Message,

        [ValidateSet("INFO","SUCCESS","WARNING","ERROR")]

        [string]$Level="INFO"

    )

    $Time = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    $Text = "[$Time] [$Level] $Message"

    Add-Content `
        -Path $Script:LogFile `
        -Value $Text

    switch($Level)
    {
        "INFO"
        {
            Write-Host $Text -ForegroundColor Cyan
        }

        "SUCCESS"
        {
            Write-Host $Text -ForegroundColor Green
        }

        "WARNING"
        {
            Write-Host $Text -ForegroundColor Yellow
        }

        "ERROR"
        {
            Write-Host $Text -ForegroundColor Red
        }
    }

}

# ============================================================
# Administrator Check
# ============================================================

function Test-WELTAdministrator
{

    $CurrentUser = New-Object Security.Principal.WindowsPrincipal `
        ([Security.Principal.WindowsIdentity]::GetCurrent())

    if(
        !$CurrentUser.IsInRole(
            [Security.Principal.WindowsBuiltinRole]::Administrator
        )
    )
    {

        Write-WELTLog `
            "Please run PowerShell as Administrator." `
            "ERROR"

        Pause

        Exit

    }

    Write-WELTLog `
        "Administrator privileges confirmed." `
        "SUCCESS"

}

# ============================================================
# Registry Engine
# ============================================================

function Set-WELTRegistry
{

    param(

        [Parameter(Mandatory)]

        [string]$Path,

        [Parameter(Mandatory)]

        [string]$Name,

        [Parameter(Mandatory)]

        $Value,

        [ValidateSet("String","ExpandString","Binary","DWord","QWord")]

        [string]$Type="DWord"

    )

    try
    {

        if(!(Test-Path $Path))
        {
            New-Item `
                -Path $Path `
                -Force | Out-Null
        }

        New-ItemProperty `
            -Path $Path `
            -Name $Name `
            -Value $Value `
            -PropertyType $Type `
            -Force | Out-Null

        Write-WELTLog `
            "$Path\$Name = $Value" `
            "SUCCESS"

    }

    catch
    {

        Write-WELTLog `
            $_.Exception.Message `
            "ERROR"

    }

}

# ============================================================
# Remove Registry
# ============================================================

function Remove-WELTRegistry
{

    param(

        [string]$Path,

        [string]$Name

    )

    try
    {

        if(Test-Path $Path)
        {

            Remove-ItemProperty `
                -Path $Path `
                -Name $Name `
                -ErrorAction SilentlyContinue

            Write-WELTLog `
                "Removed $Name" `
                "SUCCESS"

        }

    }

    catch
    {

        Write-WELTLog `
            $_.Exception.Message `
            "ERROR"

    }

}

# ============================================================
# Restart Explorer
# ============================================================

function Restart-WELTExplorer
{

    Write-WELTLog `
        "Restarting Explorer..." `
        "INFO"

    Get-Process explorer `
        -ErrorAction SilentlyContinue |

        Stop-Process -Force

    Start-Process explorer.exe

    Write-WELTLog `
        "Explorer restarted." `
        "SUCCESS"

}

# ============================================================
# GPUpdate
# ============================================================

function Invoke-WELTGPUpdate
{

    Write-WELTLog `
        "Running GPUpdate..." `
        "INFO"

    gpupdate /force

    Write-WELTLog `
        "GPUpdate completed." `
        "SUCCESS"

}

# ============================================================
# Backup Registry
# ============================================================

function Backup-WELTRegistry
{

    $File = Join-Path `
        $BackupFolder `
        ("HKCU_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".reg")

    reg export `
        "HKCU\Software\Policies" `
        $File `
        /y | Out-Null

    Write-WELTLog `
        "Registry Backup : $File" `
        "SUCCESS"

}

# ============================================================
# Header
# ============================================================

function Show-WELTHeader
{

    Clear-Host

    Write-Host ""

    Write-Host "===================================================" -ForegroundColor Cyan

    Write-Host " Windows Enterprise Lockdown Toolkit"

    Write-Host " Personalization Module"

    Write-Host " Version $Script:Version"

    Write-Host "===================================================" -ForegroundColor Cyan

    Write-Host ""

    Write-Host "Computer : $env:COMPUTERNAME"

    Write-Host "User     : $env:USERNAME"

    Write-Host "Windows  : $((Get-CimInstance Win32_OperatingSystem).Caption)"

    Write-Host "PowerShell : $($PSVersionTable.PSVersion)"

    Write-Host ""

}

# ============================================================
# Menu
# ============================================================

function Show-WELTMenu
{

    Show-WELTHeader

    Write-Host "1. Lock Personalization"

    Write-Host "2. Unlock Personalization"

    Write-Host "3. Show Current Status"

    Write-Host "4. Backup Registry"

    Write-Host "5. GPUpdate"

    Write-Host "6. Restart Explorer"

    Write-Host ""

    Write-Host "0. Exit"

    Write-Host ""

}

# ============================================================
# Main
# ============================================================

Test-WELTAdministrator

do
{

    Show-WELTMenu

    $Select = Read-Host "Select"

    switch($Select)
    {

        "1"
        {

            Write-WELTLog `
                "Lock Module ยังอยู่ใน Part 2" `
                "WARNING"

            Pause

        }

        "2"
        {

            Write-WELTLog `
                "Unlock Module ยังอยู่ใน Part 2" `
                "WARNING"

            Pause

        }

        "3"
        {

            Write-WELTLog `
                "Status Module ยังอยู่ใน Part 2" `
                "WARNING"

            Pause

        }

        "4"
        {

            Backup-WELTRegistry

            Pause

        }

        "5"
        {

            Invoke-WELTGPUpdate

            Pause

        }

        "6"
        {

            Restart-WELTExplorer

            Pause

        }

    }

}
until($Select -eq "0")

Write-WELTLog `
    "Program Closed." `
    "INFO"