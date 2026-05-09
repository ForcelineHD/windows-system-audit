[CmdletBinding()]
param(
    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$OutputPath = (Join-Path (Get-Location) "audit-output"),

    [Parameter()]
    [ValidateSet("Json", "Markdown", "All")]
    [string]$Format = "All"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Invoke-AuditCheck {
    param(
        [Parameter(Mandatory)]
        [string]$Name,

        [Parameter(Mandatory)]
        [scriptblock]$ScriptBlock
    )

    try {
        $data = & $ScriptBlock
        [pscustomobject]@{
            Name   = $Name
            Status = "ok"
            Data   = $data
            Error  = $null
        }
    }
    catch {
        [pscustomobject]@{
            Name   = $Name
            Status = "warning"
            Data   = $null
            Error  = $_.Exception.Message
        }
    }
}

function Convert-BytesToGb {
    param([Nullable[double]]$Bytes)

    if ($null -eq $Bytes -or $Bytes -le 0) {
        return 0
    }

    return [math]::Round(($Bytes / 1GB), 2)
}

function Get-SystemInventory {
    $os = Get-CimInstance -ClassName Win32_OperatingSystem
    $computer = Get-CimInstance -ClassName Win32_ComputerSystem
    $processor = Get-CimInstance -ClassName Win32_Processor | Select-Object -First 1

    $lastBoot = $os.LastBootUpTime
    $uptime = if ($lastBoot) { New-TimeSpan -Start $lastBoot -End (Get-Date) } else { $null }

    [pscustomobject]@{
        OsCaption       = $os.Caption
        OsVersion       = $os.Version
        OsBuild         = $os.BuildNumber
        Architecture    = $os.OSArchitecture
        Manufacturer    = $computer.Manufacturer
        Model           = $computer.Model
        Processor       = $processor.Name
        CpuCores        = $processor.NumberOfCores
        LogicalCpuCount = $processor.NumberOfLogicalProcessors
        MemoryGb        = Convert-BytesToGb -Bytes $computer.TotalPhysicalMemory
        LastBoot        = $lastBoot
        UptimeHours     = if ($uptime) { [math]::Round($uptime.TotalHours, 2) } else { $null }
    }
}

function Get-DiskSummary {
    Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType=3" |
        Sort-Object DeviceID |
        ForEach-Object {
            $sizeGb = Convert-BytesToGb -Bytes $_.Size
            $freeGb = Convert-BytesToGb -Bytes $_.FreeSpace
            $freePercent = if ($sizeGb -gt 0) { [math]::Round(($freeGb / $sizeGb) * 100, 2) } else { 0 }

            [pscustomobject]@{
                Drive       = $_.DeviceID
                FileSystem  = $_.FileSystem
                SizeGb      = $sizeGb
                FreeGb      = $freeGb
                FreePercent = $freePercent
                LowSpace    = $freePercent -lt 15
            }
        }
}

function Get-ServiceSummary {
    $services = Get-CimInstance -ClassName Win32_Service
    $stoppedAutomatic = $services |
        Where-Object { $_.StartMode -eq "Auto" -and $_.State -ne "Running" } |
        Sort-Object Name |
        Select-Object -First 50 Name, DisplayName, State, StartMode

    [pscustomobject]@{
        TotalServices             = @($services).Count
        RunningServices           = @($services | Where-Object { $_.State -eq "Running" }).Count
        StoppedAutomaticServices  = @($stoppedAutomatic).Count
        StoppedAutomaticTopSample = @($stoppedAutomatic)
    }
}

function Get-UpdateSummary {
    $hotfixes = Get-HotFix | Sort-Object InstalledOn -Descending
    $latest = $hotfixes | Select-Object -First 1

    [pscustomobject]@{
        HotfixCount          = @($hotfixes).Count
        LatestHotfixId       = $latest.HotFixID
        LatestHotfixDate     = $latest.InstalledOn
        RecentHotfixSample   = @($hotfixes | Select-Object -First 10 HotFixID, Description, InstalledOn)
        RebootCheckAvailable = $false
        RebootCheckNote      = "Registry-based reboot checks are intentionally not included in this public-safe read-only foundation."
    }
}

function Get-SecuritySummary {
    $defender = if (Get-Command Get-MpComputerStatus -ErrorAction SilentlyContinue) {
        Get-MpComputerStatus | Select-Object AMServiceEnabled, AntivirusEnabled, AntispywareEnabled, RealTimeProtectionEnabled, NISEnabled
    }
    else {
        $null
    }

    $firewall = if (Get-Command Get-NetFirewallProfile -ErrorAction SilentlyContinue) {
        Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction
    }
    else {
        $null
    }

    $bitLocker = if (Get-Command Get-BitLockerVolume -ErrorAction SilentlyContinue) {
        Get-BitLockerVolume | Select-Object MountPoint, ProtectionStatus, VolumeStatus, EncryptionPercentage
    }
    else {
        $null
    }

    [pscustomobject]@{
        Defender  = $defender
        Firewall  = $firewall
        BitLocker = $bitLocker
    }
}

function Get-NetworkSummary {
    if (-not (Get-Command Get-NetAdapter -ErrorAction SilentlyContinue)) {
        return [pscustomobject]@{
            Available    = $false
            AdapterCount = 0
            UpCount      = 0
            DownCount    = 0
            Note         = "Get-NetAdapter is not available on this system."
        }
    }

    $adapters = Get-NetAdapter
    [pscustomobject]@{
        Available    = $true
        AdapterCount = @($adapters).Count
        UpCount      = @($adapters | Where-Object { $_.Status -eq "Up" }).Count
        DownCount    = @($adapters | Where-Object { $_.Status -ne "Up" }).Count
        Note         = "Adapter names, IP addresses, and hardware addresses are not exported by default."
    }
}

function New-MarkdownReport {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$Report
    )

    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add("# Windows System Audit Report")
    $lines.Add("")
    $lines.Add("Generated: $($Report.GeneratedAt)")
    $lines.Add("")
    $lines.Add("> Review this local report before sharing. Do not publish reports that contain private machine details.")
    $lines.Add("")

    foreach ($check in $Report.Checks) {
        $lines.Add("## $($check.Name)")
        $lines.Add("")
        $lines.Add(("Status: ``{0}``" -f $check.Status))
        $lines.Add("")

        if ($check.Error) {
            $lines.Add("Warning: $($check.Error)")
            $lines.Add("")
            continue
        }

        $json = $check.Data | ConvertTo-Json -Depth 8
        $lines.Add('```json')
        $lines.Add($json)
        $lines.Add('```')
        $lines.Add("")
    }

    $lines -join [Environment]::NewLine
}

$resolvedOutputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
New-Item -ItemType Directory -Path $resolvedOutputPath -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$checks = @(
    Invoke-AuditCheck -Name "System Inventory" -ScriptBlock { Get-SystemInventory }
    Invoke-AuditCheck -Name "Disk Summary" -ScriptBlock { Get-DiskSummary }
    Invoke-AuditCheck -Name "Service Summary" -ScriptBlock { Get-ServiceSummary }
    Invoke-AuditCheck -Name "Update Summary" -ScriptBlock { Get-UpdateSummary }
    Invoke-AuditCheck -Name "Security Summary" -ScriptBlock { Get-SecuritySummary }
    Invoke-AuditCheck -Name "Network Summary" -ScriptBlock { Get-NetworkSummary }
)

$report = [pscustomobject]@{
    Tool        = "windows-system-audit"
    Version     = "0.1.0"
    GeneratedAt = (Get-Date).ToString("o")
    Safety      = [pscustomobject]@{
        ReadOnly              = $true
        ModifiesServices      = $false
        EditsRegistry         = $false
        CollectsCredentials   = $false
        SendsDataExternally   = $false
        ExportsPrivateIpsByDefault = $false
    }
    Checks      = $checks
}

$written = [System.Collections.Generic.List[string]]::new()

if ($Format -in @("Json", "All")) {
    $jsonPath = Join-Path $resolvedOutputPath "windows-system-audit-$timestamp.json"
    $report | ConvertTo-Json -Depth 10 | Set-Content -Path $jsonPath -Encoding UTF8
    $written.Add($jsonPath)
}

if ($Format -in @("Markdown", "All")) {
    $markdownPath = Join-Path $resolvedOutputPath "windows-system-audit-$timestamp.md.report"
    New-MarkdownReport -Report $report | Set-Content -Path $markdownPath -Encoding UTF8
    $written.Add($markdownPath)
}

[pscustomobject]@{
    Ok          = $true
    OutputPath  = $resolvedOutputPath
    Files       = @($written)
    Warning     = "Generated reports may contain local system details. Review before sharing and do not commit report output."
}
