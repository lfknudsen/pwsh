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
#>

param(
    [ScriptBlock]$Command,
    [Parameter()][UInt32]$Runs = 5
)

if ($Runs -le 0) {
    Write-Error "-Runs must be a positive number, but was $Runs."
    Exit 1
}

$Results = [System.Collections.ArrayList]::new($Runs)
$Max = [Int64]::MinValue
$Min = [Int64]::MaxValue
$Total = [Int64]0
for ([Uint32]$i = 0; $i -lt $Runs; $i++) {
    $Out = Measure-Command $Command | Select-Object @{ Label = "ms"; Expression = { $_.TotalMilliseconds } }
    $Value = $Out.ms
    if ($Value -gt $Max) {
        $Max = $Value
    }
    elseif ($Value -lt $Min ) {
        $Min = $Value
    }
    $Results.Add($Value) 1> $null
    $Total += $Value
}
$Results.Sort()
Write-Host "Results were:"
Write-Host "Runs: $Runs"
Write-Host "Max:  ${Max}ms"
Write-Host "Min:  ${Min}ms"
Write-Host "Mean: $($Total / $Runs)ms"
if ($Runs -ge 20) {
    $NumberToSkip = [Math]::Round($Runs * 0.05)
    $Slow95 = 0
    $Fast95 = 0
    for ($i = $NumberToSkip; $i -lt $Results.Count; $i++) {
        $Slow95 += $Results[$i]
    }
    for ($i = 0; $i -lt $Results.Count - $NumberToSkip; $i++) {
        $Fast95 += $Results[$i]
    }
    Write-Host "Slowest 95%: $($Slow95 / ($Runs - $NumberToSkip))ms"
    Write-Host "Fastest 95%: $($Fast95 / ($Runs - $NumberToSkip))ms"
}