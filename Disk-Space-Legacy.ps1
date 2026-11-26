<#
.SYNOPSIS
Shows the total size and free space left on each drive in a table.
Uses the deprecated/legacy cmdlet `Get-WmiObject`.
.DESCRIPTION
Shows the total size and free space left on each drive in a table.
Windows exclusive.
Uses the deprecated/legacy cmdlet `Get-WmiObject`.
.LINK
Disk-Space
#>

$obj = Get-WmiObject -Class Win32_LogicalDisk -ComputerName LOCALHOST
# 2 = Removable disk. 3 = Local drive. 4 = Network drive. 5 = CD-ROM. 6 = RAM drive.
$obj.Where({ $_.DriveType -ge 2 -and $_.DriveType -le 6 }) `
| Format-Table @{
    Label      = "Disk"
    Expression = { $_.DeviceID }
}, @{
    Label      = "Total size"
    # 7 = Label.Count - " GB".Count
    # 2 = 2 decimal places, which is what we round it to
    Expression = { 
        if ($_.Size -ne $null) {
            "{0,7:N2} GB" -f [Math]::Round($_.Size / 1.00GB, 2)
        } else {
            ""
        }
    }
    Alignment  = "right"
},
@{
    Name       = "Free space"
    # 7 = Label.Count - " GB".Count
    # 2 = 2 decimal places, which is what we round it to
    Expression = { 
        if ($_.FreeSpace -ne $null) {
            "{0,7:N2} GB" -f [Math]::Round($_.FreeSpace / 1.00GB, 2)
        } else {
            ""
        }
    }
    Alignment  = "right"
}