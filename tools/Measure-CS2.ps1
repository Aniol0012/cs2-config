# Capture CS2 frame intervals with NVIDIA's bundled PresentMon, or inspect a saved CSV.
[CmdletBinding(DefaultParameterSetName = 'Capture')]
param(
    [Parameter(ParameterSetName = 'Capture')]
    [ValidateRange(10, 300)]
    [int]$Seconds = 60,

    [Parameter(Mandatory, ParameterSetName = 'Analyze')]
    [string]$Csv
)

$ErrorActionPreference = 'Stop'
if ($PSCmdlet.ParameterSetName -eq 'Capture') {
    $game = Get-Process -Name cs2 -ErrorAction SilentlyContinue
    if (@($game).Count -ne 1 -or !$game) { throw 'Start CS2 and load a local demo first.' }

    $exe = Join-Path $env:ProgramFiles 'NVIDIA Corporation\FrameViewSDK\bin\PresentMon_x64.exe'
    if (!(Test-Path -LiteralPath $exe)) { throw 'NVIDIA FrameView SDK missing. Use -Csv with a PresentMon export.' }
    $signature = Get-AuthenticodeSignature -FilePath $exe
    if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'O=NVIDIA Corporation,') {
        throw 'Could not verify the NVIDIA signature on PresentMon.'
    }

    $dir = Join-Path $env:LOCALAPPDATA 'CS2-Config\Captures'
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $Csv = Join-Path $dir ("cs2-{0:yyyyMMdd-HHmmss-fff}.csv" -f (Get-Date))
    Write-Host "Return to CS2 now. Capture starts in 10 seconds and lasts $Seconds seconds."
    $options = @(
        '--process_id', $game.Id, '--session_name', "CS2Perf-$PID",
        '--delay', '10', '--timed', $Seconds, '--terminate_after_timed',
        '--no_track_input', '--no_console_stats', '--v1_metrics', '--output_file', ('"' + $Csv + '"')
    )
    $run = Start-Process -FilePath $exe -ArgumentList $options -WindowStyle Hidden -Wait -PassThru
    if ($run.ExitCode -ne 0 -or !(Test-Path -LiteralPath $Csv)) {
        throw "PresentMon exited with code $($run.ExitCode). Check ETW permissions or use -Csv."
    }
}

# Keep only the main swap chain. An overlay or a second window can submit its own frames.
$groups = Import-Csv -LiteralPath $Csv | Where-Object { $_.Application -eq 'cs2.exe' } |
    Group-Object -Property ProcessID, SwapChainAddress | Sort-Object Count -Descending
if (!$groups) { throw 'No cs2.exe frames in this capture.' }
$frames = ($groups | Select-Object -First 1).Group
if ($frames[0].PSObject.Properties.Name -notcontains 'MsBetweenPresents') {
    throw 'Expected a PresentMon CSV with MsBetweenPresents. Export using --v1_metrics.'
}
$intervals = [Collections.Generic.List[double]]::new()
foreach ($frame in $frames) {
    $ms = 0.0
    if ([double]::TryParse($frame.MsBetweenPresents, [Globalization.NumberStyles]::Float,
            [Globalization.CultureInfo]::InvariantCulture, [ref]$ms) -and $ms -gt 0 -and ![double]::IsInfinity($ms)) {
        $intervals.Add($ms)
    }
}
if ($intervals.Count -lt 100) { throw 'Fewer than 100 valid intervals. Capture a longer segment.' }
$intervals.Sort()
$mean = ($intervals | Measure-Object -Average).Average
[pscustomobject]@{
    Intervals  = $intervals.Count
    Seconds    = [math]::Round($mean * $intervals.Count / 1000, 2)
    AverageFPS = [math]::Round(1000 / $mean, 1)
    P99ms      = [math]::Round($intervals[[math]::Ceiling(0.99 * $intervals.Count) - 1], 2)
    WorstMs    = [math]::Round($intervals[-1], 2)
    Over16ms   = ($intervals -gt 16).Count
    Over33ms   = ($intervals -gt 33).Count
    File       = (Resolve-Path -LiteralPath $Csv).Path
}
