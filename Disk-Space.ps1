<#
.SYNOPSIS
Shows the total size and free space left on each drive in a table.
.DESCRIPTION
Shows the total size and free space left on each drive in a table.
Windows exclusive.
.LINK
Disk-Space-Legacy
#>
$obj = Get-CimInstance -Class Win32_LogicalDisk
$obj.Where({ $_.DriveType -ge 2 -and $_.DriveType -le 6 })`
| Format-Table @{
    Label = "Disk"
    Expression = { $_.DeviceID }
},
@{
    Label = "Total size"
    Expression = {
        if ($null -ne $_.Size) {
            "{0,7:N2} GB" -f [Math]::Round($_.Size / 1.00GB, 2)
        } else {
            ""
        }
    }
    Alignment  = "right"
},
@{
    Label = "Free space"
    Expression = { 
        if ($null -ne $_.FreeSpace) {
            "{0,7:N2} GB" -f [Math]::Round($_.FreeSpace / 1.00GB, 2)
        } else {
            ""
        }
    }
    Alignment  = "right"
}

