<#
.SYNOPSIS
Measure the average execution time of a script block.
.DESCRIPTION
Measure the average execution time of a script block, outputting the
max, min, mean, mean of shortest 95%, and mean of fastest 95%.
.PARAMETER Command
The script block to execute and measure. Mandatory (despite what the syntax section says).
.PARAMETER Runs
The number of times to execute the script block.
.PARAMETER Unit
Determines the output unit, if any. Acceptable options are:
"Ms"/"Milliseconds",
"S"/"Seconds",
"M"/"Minutes",
"H"/"Hours",
"D"/"Days",
"T"/"Ticks".
Milliseconds and ticks are output as integers; everything else is a floating-point number. 
#>
param(
    [ScriptBlock]$Command = $null,
    [Parameter()][UInt32]$Runs = 5,
    [Parameter()][String]$Unit = ""
)

if ($null -eq $Command) {
    Write-Error "Must supply a script block."
    Exit 1
}
if ($Runs -le 0) {
    Write-Error "-Runs must be a positive number, but was $Runs."
    Exit 1
}

enum TimeUnit {
    None = 0
    Milliseconds = 1
    Seconds = 2
    Minutes = 3
    Hours = 4
    Days = 5
    Ticks = 6
}

$UnitUsed = [TimeUnit]::None

switch ($Unit) {
    "Ms" { $UnitUsed = [TimeUnit]::Milliseconds }
    "Milliseconds" { $UnitUsed = [TimeUnit]::Milliseconds }
    "S" { $UnitUsed = [TimeUnit]::Seconds }
    "Seconds" { $UnitUsed = [TimeUnit]::Seconds }
    "M" { $UnitUsed = [TimeUnit]::Minutes }
    "Minutes" { $UnitUsed = [TimeUnit]::Minutes }
    "H" { $UnitUsed = [TimeUnit]::Hours }
    "Hours" { $UnitUsed = [TimeUnit]::Hours }
    "D" { $UnitUsed = [TimeUnit]::Days }
    "Days" { $UnitUsed = [TimeUnit]::Days }
    "T" { $UnitUsed = [TimeUnit]::Ticks }
    "Ticks" { $UnitUsed = [TimeUnit]::Ticks }
    default {}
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

    switch ($UnitUsed) {
        "$([TimeUnit]::Milliseconds)" { $Value = $Value.TotalMilliseconds }
        "$([TimeUnit]::Seconds)" { $Value = $Value.TotalSeconds }
        "$([TimeUnit]::Minutes)" { $Value = $Value.TotalMinutes }
        "$([TimeUnit]::Hours)" { $Value = $Value.TotalHours }
        "$([TimeUnit]::Days)" { $Value = $Value.TotalDays }
        "$([TimeUnit]::Ticks)" { $Value = $Value.Ticks }
        default {}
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

if ($Runs -eq 1) {
    $Min = $Max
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