<#
.SYNOPSIS
Convert a number of bytes into human-readable text.

.DESCRIPTION
Convert a number of bytes into human-readable text.

.PARAMETER Bytes
The number in bytes.
#>

param(
    [Parameter(
        Mandatory,
        ValueFromPipeline,
        ValueFromRemainingArguments
    )][Uint32[]]$Bytes
)

process {
    foreach ($Size in $Bytes) {
        $SizeText = "$Size"
        $Unit = " B"
        $Length = $SizeText.Length
        if ($Length -gt 15) {
            $SizeText = ($Size / 1000000000000000.0)
            $Unit = "PB"
        }
        elseif ($Length -gt 12) {
            $SizeText = ($Size / 1000000000000.0)
            $Unit = "TB"
        }
        elseif ($Length -gt 9) {
            $SizeText = ($Size / 1000000000.0)
            $Unit = "GB"
        }
        elseif ($Length -gt 6) {
            $SizeText = ($Size / 1000000.0)
            $Unit = "MB"
        }
        elseif ($Length -gt 3) {
            $SizeText = ($Size / 1000.0)
            $Unit = "kB"
        }

        $SizeText = "$([Math]::Round($SizeText,2))"
        $DotIndex = $SizeText.IndexOf('.')
        if ($DotIndex -eq -1) {
            $SizeText = "$SizeText.00"
        } elseif ($SizeText.Length - $DotIndex -eq 1) {
            $SizeText = "$SizeText0"
        }
        Write-Output "$SizeText $Unit"
    }
}
