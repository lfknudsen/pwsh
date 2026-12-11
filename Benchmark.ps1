<#
.SYNOPSIS
Measure the average execution time of a script block.
.DESCRIPTION
Measure the average execution time of a script block, outputting the
max, min, mean, mean of shortest 95%, and mean of fastest 95%.
.PARAMETER Command
The script block to execute and measure.
.PARAMETER Runs
The number of times to execute the script block.
.PARAMETER Ms
If set, output is displayed in milliseconds. Overrides -S.
.PARAMETER S
If set, output is displayed in seconds.
#>
param(
    [ScriptBlock]$Command = $null,
    [Parameter()][UInt32]$Runs = 5,
    [Parameter()][Switch]$Ms = $false,
    [Parameter()][Switch]$S = $false
)

if ($null -eq $Command) {
    Write-Error "Must supply a script block."
    Exit 1
}
if ($Runs -le 0) {
    Write-Error "-Runs must be a positive number, but was $Runs."
    Exit 1
}

$Results = [System.Collections.ArrayList]::new($Runs)
$Max = [Int64]::MinValue
$Min = [Int64]::MaxValue
$Mean = [Uint64] 0

$TotalRunsText = "$Runs"
$PaddingText = Repeat $TotalRunsText.Length " "
$Verbose = $PSCmdlet.MyInvocation.BoundParameters.ContainsKey('Verbose')
for ([Uint32]$i = 1; $i -le $Runs; $i++) {
    if ($Verbose) {
        $Text = "$i"
        $LengthDifference = $TotalRunsText.Length - $Text.Length
        if ($LengthDifference -lt $PaddingText.Length) {
            $PaddingText = Repeat $LengthDifference " "
        }
        Write-Host -NoNewline "`r$PaddingText$Text/$TotalRunsText"
    }
    $Value = Measure-Command $Command
    if ($ms) {
        $Value = $Value.TotalMilliseconds
    } elseif ($s) {
        $Value = $Value.TotalSeconds
    }

    if ($Value -gt $Max) {
        $Max = $Value
    }
    elseif ($Value -lt $Min ) {
        $Min = $Value
    }
    $Results.Add($Value) 1> $null
    $Mean += $Value / $Runs
}

$Results.Sort()
$Output = [PSCustomObject] @{
    "Runs"        = $Runs;
    "Max"         = $Max;
    "Min"         = $Min;
    "Mean"        = $Mean;
    "Slowest 95%" = 0;
    "Fastest 95%" = 0; 
}
$NumberToSkip = [Math]::Round($Runs * 0.05)
$Slow95 = 0
$Fast95 = 0
$Unskipped = ($Runs - $NumberToSkip)
for ($i = $NumberToSkip; $i -lt $Results.Count; $i++) {
    $Slow95 += $Results[$i] / $Unskipped
}
for ($i = 0; $i -lt $Results.Count - $NumberToSkip; $i++) {
    $Fast95 += $Results[$i] / $Unskipped
}
$Output."Slowest 95%" = $Slow95
$Output."Fastest 95%" = $Fast95

if ($Verbose) {
    $PaddingText = Repeat $($TotalRunsText.Length * 2 + 1) " "
    Write-Host -NoNewline "`r$PaddingText"
}

Write-Output $Output