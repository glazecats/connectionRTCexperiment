param(
    [switch]$SkipExisting = $true,
    [int]$BandwidthBps = 10000000
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$rootDir = [System.IO.Path]::GetFullPath((Join-Path $scriptDir ".."))
$runnerPath = Join-Path $scriptDir "run_local_factor_experiment.ps1"
$summaryCsvFullPath = Join-Path $rootDir "results\factor_experiments\factorial_72_summary.csv"

New-Item -ItemType Directory -Force -Path (Split-Path $summaryCsvFullPath -Parent) | Out-Null

$sourceFiles = Get-ChildItem -LiteralPath (Join-Path $rootDir "inputs\sources") -File | Sort-Object Length -Descending
if ($sourceFiles.Count -lt 2) {
    throw "Expected at least two source files in inputs/sources"
}

$footballSource = $sourceFiles[0].FullName
$newsSource = $sourceFiles[-1].FullName

$contents = @(
    [ordered]@{
        label = "football_dynamic"
        source = $footballSource
        start = "00:02:10"
    },
    [ordered]@{
        label = "news_static"
        source = $newsSource
        start = "00:00:03"
    }
)

$resolutions = @(
    [ordered]@{ label = "1080p"; width = 1920; height = 1080 },
    [ordered]@{ label = "720p"; width = 1280; height = 720 },
    [ordered]@{ label = "480p"; width = 854;  height = 480  },
    [ordered]@{ label = "240p"; width = 426;  height = 240  }
)

$clarities = @(
    [ordered]@{ label = "normal";      filter = "" },
    [ordered]@{ label = "blur_light";  filter = "gblur=sigma=1.2" },
    [ordered]@{ label = "blur_strong"; filter = "gblur=sigma=2.5" }
)

$fpsLevels = @(30, 20, 10)

$cases = foreach ($content in $contents) {
    foreach ($resolution in $resolutions) {
        foreach ($clarity in $clarities) {
            foreach ($fps in $fpsLevels) {
                [ordered]@{
                    name = "{0}_r{1}_c{2}_f{3}" -f $content.label, $resolution.label, $clarity.label, $fps
                    content = $content.label
                    source = $content.source
                    start = $content.start
                    resolution = $resolution.label
                    width = $resolution.width
                    height = $resolution.height
                    clarity = $clarity.label
                    preprocess = $clarity.filter
                    fps = $fps
                }
            }
        }
    }
}

$rows = @()
$total = $cases.Count
$index = 0

foreach ($case in $cases) {
    $index += 1
    $summaryJsonFullPath = Join-Path $rootDir "results\factor_experiments\summaries\$($case.name).json"
    if ($SkipExisting -and (Test-Path -LiteralPath $summaryJsonFullPath)) {
        $result = Get-Content $summaryJsonFullPath -Raw | ConvertFrom-Json
        Write-Host ("[{0}/{1}] reuse {2}" -f $index, $total, $case.name)
    }
    else {
        Write-Host ("[{0}/{1}] run   {2}" -f $index, $total, $case.name)
        $result = & $runnerPath `
            -Name $case.name `
            -SourcePath $case.source `
            -StartTime $case.start `
            -DurationSeconds 15 `
            -Width $case.width `
            -Height $case.height `
            -Fps $case.fps `
            -BandwidthBps $BandwidthBps `
            -PreprocessFilter $case.preprocess `
            -Category "factorial_72" `
            -Level ("r{0}_c{1}_f{2}" -f $case.resolution, $case.clarity, $case.fps) `
            -Content $case.content
    }

    $rows += [pscustomobject]@{
        case = $case.name
        content = $case.content
        resolution = $case.resolution
        width = $case.width
        height = $case.height
        clarity = $case.clarity
        fps = $case.fps
        start_time = $case.start
        bandwidth_bps = $BandwidthBps
        offset = $result.offset
        sample_vmaf = $result.sample_vmaf
        final_vmaf = $result.final_vmaf
        decoded_frames = $result.decoded_frames
        recv_width = $result.recv_width
        recv_height = $result.recv_height
        bitrate_kbps_s0 = $result.bitrate_kbps_s0
        blocky_percent = $result.blocky_percent
        freezes_per_min = $result.freezes_per_min
        harmonic_fps = $result.harmonic_fps
        preview_rel = $result.preview_rel
        output_video_rel = $result.output_video_rel
        receiver_log_rel = $result.receiver_log_rel
        frame_align_rel = $result.frame_align_rel
        vmaf_rel = $result.vmaf_rel
    }

    $rows | Sort-Object content, resolution, clarity, fps | Export-Csv -NoTypeInformation $summaryCsvFullPath
}

Write-Host "Done:"
Write-Host $summaryCsvFullPath
