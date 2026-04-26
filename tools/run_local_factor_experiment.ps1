param(
    [Parameter(Mandatory = $true)]
    [string]$Name,

    [Parameter(Mandatory = $true)]
    [string]$SourcePath,

    [Parameter(Mandatory = $true)]
    [string]$StartTime,

    [int]$DurationSeconds = 15,
    [int]$Width = 640,
    [int]$Height = 360,
    [int]$Fps = 30,
    [int]$BandwidthBps = 10000000,
    [int]$AlignmentMaxOffset = 10,
    [int]$AlignmentFrames = 120,
    [string]$PreprocessFilter = "",
    [string]$Category = "",
    [string]$Level = "",
    [string]$Content = ""
)

$ErrorActionPreference = "Stop"

 function New-RelativePath {
     param(
         [Parameter(Mandatory = $true)]
         [string]$BasePath,
 
         [Parameter(Mandatory = $true)]
         [string]$TargetPath
     )
 
    $baseFullPath = [System.IO.Path]::GetFullPath($BasePath)
    $targetFullPath = [System.IO.Path]::GetFullPath($TargetPath)
    $baseUri = [System.Uri]($baseFullPath.TrimEnd('\') + '\')
    $targetUri = [System.Uri]($targetFullPath)
     return [System.Uri]::UnescapeDataString(
         $baseUri.MakeRelativeUri($targetUri).ToString().Replace('/', '\')
     )
 }

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$rootDir = [System.IO.Path]::GetFullPath((Join-Path $scriptDir ".."))
$sourceFullPath = if ([System.IO.Path]::IsPathRooted($SourcePath)) {
    [System.IO.Path]::GetFullPath($SourcePath)
}
else {
    [System.IO.Path]::GetFullPath((Join-Path $rootDir $SourcePath))
}
if (-not (Test-Path -LiteralPath $sourceFullPath)) {
    throw "Source file not found: $sourceFullPath"
}

$tmpCaseDir = Join-Path $rootDir "tmp\factor_experiments\$Name"
$outputCaseDir = Join-Path $rootDir "outputs\factor_experiments\$Name"
$logCaseDir = Join-Path $rootDir "logs\factor_experiments\$Name"
$alignDir = Join-Path $rootDir "results\alignment\factor_experiments"
$vmafDir = Join-Path $rootDir "results\vmaf\factor_experiments"
$summaryDir = Join-Path $rootDir "results\factor_experiments\summaries"

New-Item -ItemType Directory -Force -Path $tmpCaseDir, $outputCaseDir, $logCaseDir, $alignDir, $vmafDir, $summaryDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $outputCaseDir "received"), (Join-Path $outputCaseDir "preview"), (Join-Path $vmafDir "tmp") | Out-Null

$inputYuvFullPath = Join-Path $tmpCaseDir "input.yuv"
$referenceY4mFullPath = Join-Path $tmpCaseDir "reference.y4m"
$senderConfigFullPath = Join-Path $tmpCaseDir "sender.json"
$receiverConfigFullPath = Join-Path $tmpCaseDir "receiver.json"
$outputVideoFullPath = Join-Path $outputCaseDir "received\out.yuv"
$outputAudioFullPath = Join-Path $outputCaseDir "received\out.wav"
$previewFullPath = Join-Path $outputCaseDir "preview\out_preview.mp4"
$senderLogFullPath = Join-Path $logCaseDir "sender.log"
$receiverLogFullPath = Join-Path $logCaseDir "receiver.log"
$beLogFullPath = Join-Path $logCaseDir "bandwidth_estimator_probe.log"
$frameAlignCsvFullPath = Join-Path $alignDir "frame_align_$Name.csv"
$summaryJsonFullPath = Join-Path $summaryDir "$Name.json"

Remove-Item -Force -ErrorAction SilentlyContinue `
    $inputYuvFullPath, $referenceY4mFullPath, $senderConfigFullPath, $receiverConfigFullPath, `
    $outputVideoFullPath, $outputAudioFullPath, $previewFullPath, `
    $senderLogFullPath, $receiverLogFullPath, $beLogFullPath, `
    $frameAlignCsvFullPath, $summaryJsonFullPath

$filterParts = @()
if (-not [string]::IsNullOrWhiteSpace($PreprocessFilter)) {
    $filterParts += $PreprocessFilter
}
$filterParts += "scale=${Width}:${Height}:flags=lanczos"
$filterParts += "fps=${Fps}"
$filterParts += "format=yuv420p"
$vf = $filterParts -join ","

ffmpeg -v error -y -ss $StartTime -t $DurationSeconds -i $sourceFullPath -vf $vf -an -pix_fmt yuv420p -f rawvideo $inputYuvFullPath
ffmpeg -v error -y -ss $StartTime -t $DurationSeconds -i $sourceFullPath -vf $vf -an -pix_fmt yuv420p $referenceY4mFullPath

$senderConfig = [ordered]@{
    serverless_connection = [ordered]@{
        sender = [ordered]@{
            enabled = $true
            dest_ip = "127.0.0.1"
            dest_port = 8000
        }
        receiver = [ordered]@{
            enabled = $false
            listening_ip = "0.0.0.0"
            listening_port = 8000
        }
        autoclose = $DurationSeconds
    }
    bwe_feedback_duration = 100
    video_source = [ordered]@{
        video_disabled = [ordered]@{ enabled = $false }
        webcam = [ordered]@{ enabled = $false }
        video_file = [ordered]@{
            enabled = $true
            height = $Height
            width = $Width
            fps = $Fps
            file_path = (New-RelativePath -BasePath $rootDir -TargetPath $inputYuvFullPath).Replace('\', '/')
        }
    }
    audio_source = [ordered]@{
        microphone = [ordered]@{ enabled = $false }
        audio_file = [ordered]@{
            enabled = $true
            file_path = "inputs/audio/silent.wav"
        }
    }
    save_to_file = [ordered]@{ enabled = $false }
    logging = [ordered]@{
        enabled = $true
        log_output_path = (New-RelativePath -BasePath $rootDir -TargetPath $senderLogFullPath).Replace('\', '/')
    }
}

$receiverConfig = [ordered]@{
    serverless_connection = [ordered]@{
        sender = [ordered]@{ enabled = $false }
        receiver = [ordered]@{
            enabled = $true
            listening_ip = "0.0.0.0"
            listening_port = 8000
        }
        autoclose = $DurationSeconds
    }
    bwe_feedback_duration = 100
    video_source = [ordered]@{
        video_disabled = [ordered]@{ enabled = $true }
        webcam = [ordered]@{ enabled = $false }
        video_file = [ordered]@{
            enabled = $false
            height = $Height
            width = $Width
            fps = $Fps
            file_path = ""
        }
    }
    audio_source = [ordered]@{
        microphone = [ordered]@{ enabled = $false }
        audio_file = [ordered]@{
            enabled = $true
            file_path = "inputs/audio/silent.wav"
        }
    }
    save_to_file = [ordered]@{
        enabled = $true
        audio = [ordered]@{
            file_path = (New-RelativePath -BasePath $rootDir -TargetPath $outputAudioFullPath).Replace('\', '/')
        }
        video = [ordered]@{
            width = $Width
            height = $Height
            fps = $Fps
            file_path = (New-RelativePath -BasePath $rootDir -TargetPath $outputVideoFullPath).Replace('\', '/')
        }
    }
    logging = [ordered]@{
        enabled = $true
        log_output_path = (New-RelativePath -BasePath $rootDir -TargetPath $receiverLogFullPath).Replace('\', '/')
    }
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText(
    $senderConfigFullPath,
    ($senderConfig | ConvertTo-Json -Depth 8),
    $utf8NoBom
)
[System.IO.File]::WriteAllText(
    $receiverConfigFullPath,
    ($receiverConfig | ConvertTo-Json -Depth 8),
    $utf8NoBom
)

$dockerRoot = $rootDir -replace "\\", "/"
$containerName = "alphartc_factor_$($Name.ToLowerInvariant().Replace('_', '-'))"
$senderConfigRel = (New-RelativePath -BasePath $rootDir -TargetPath $senderConfigFullPath).Replace('\', '/')
$receiverConfigRel = (New-RelativePath -BasePath $rootDir -TargetPath $receiverConfigFullPath).Replace('\', '/')
$beLogRel = (New-RelativePath -BasePath $rootDir -TargetPath $beLogFullPath).Replace('\', '/')

$existing = docker ps -a --filter "name=^$containerName$" --format "{{.Names}}"
if ($existing) {
    docker rm -f $containerName | Out-Null
}

$null = docker run -d --rm --name $containerName `
    -v "${dockerRoot}:/app" `
    -w /app `
    -e BANDWIDTH_ESTIMATOR_BPS=$BandwidthBps `
    -e BANDWIDTH_ESTIMATOR_LOG_PATH=$beLogRel `
    alphartc:pyinfer-fix `
    peerconnection_serverless $receiverConfigRel

Start-Sleep -Seconds 2
docker exec $containerName peerconnection_serverless $senderConfigRel *> $null

for ($i = 0; $i -lt ($DurationSeconds + 30); $i++) {
    $running = docker ps --filter "name=^$containerName$" --format "{{.Names}}"
    if (-not $running) {
        break
    }
    Start-Sleep -Seconds 1
}

ffmpeg -v error -y -i $outputVideoFullPath -c:v libx264 -pix_fmt yuv420p -movflags +faststart $previewFullPath

$rows = @()
for ($offset = 0; $offset -le $AlignmentMaxOffset; $offset++) {
    $tmpJson = Join-Path $vmafDir "tmp\$($Name)_offset$offset.json"
    $tmpJsonRel = (New-RelativePath -BasePath $rootDir -TargetPath $tmpJson).Replace('\', '/')
    ffmpeg -v error -y -i $referenceY4mFullPath -i $outputVideoFullPath -lavfi "[0:v]trim=start_frame=${offset}:end_frame=$($offset + $AlignmentFrames),setpts=PTS-STARTPTS[ref];[1:v]trim=start_frame=0:end_frame=$AlignmentFrames,setpts=PTS-STARTPTS[dist];[dist][ref]libvmaf=log_fmt=json:log_path=$tmpJsonRel" -f null - | Out-Null
    $tmpMetrics = Get-Content $tmpJson -Raw | ConvertFrom-Json
    $rows += [pscustomobject]@{
        case = $Name
        offset = $offset
        sample_vmaf = [math]::Round([double]$tmpMetrics.pooled_metrics.vmaf.mean, 6)
    }
}
$rows | Export-Csv -NoTypeInformation $frameAlignCsvFullPath

$best = $rows | Sort-Object { [double]$_.sample_vmaf } -Descending | Select-Object -First 1
$finalVmafFullPath = Join-Path $vmafDir "vmaf_$($Name)_aligned_offset$($best.offset).json"
$finalVmafRel = (New-RelativePath -BasePath $rootDir -TargetPath $finalVmafFullPath).Replace('\', '/')
ffmpeg -v error -y -i $referenceY4mFullPath -i $outputVideoFullPath -lavfi "[0:v]trim=start_frame=$($best.offset),setpts=PTS-STARTPTS[ref];[1:v]setpts=PTS-STARTPTS[dist];[dist][ref]libvmaf=log_fmt=json:log_path=$finalVmafRel" -f null - | Out-Null
$finalMetrics = Get-Content $finalVmafFullPath -Raw | ConvertFrom-Json

$receiverLines = Get-Content $receiverLogFullPath
function Get-LastMetricValue {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Pattern
    )
    $line = ($receiverLines | Select-String -Pattern $Pattern | Select-Object -Last 1).Line
    if (-not $line) {
        return ""
    }
    return ([regex]::Match($line, "\d+$")).Value
}

$summary = [ordered]@{
    case = $Name
    content = $Content
    category = $Category
    level = $Level
    source_path = $SourcePath
    start_time = $StartTime
    duration_seconds = $DurationSeconds
    width = $Width
    height = $Height
    fps = $Fps
    preprocess_filter = $PreprocessFilter
    bandwidth_bps = $BandwidthBps
    offset = [int]$best.offset
    sample_vmaf = [math]::Round([double]$best.sample_vmaf, 3)
    final_vmaf = [math]::Round([double]$finalMetrics.pooled_metrics.vmaf.mean, 3)
    decoded_frames = Get-LastMetricValue -Pattern "Frames decoded \d+"
    recv_width = Get-LastMetricValue -Pattern "ReceivedWidthInPixels \d+"
    recv_height = Get-LastMetricValue -Pattern "ReceivedHeightInPixels \d+"
    bitrate_kbps_s0 = Get-LastMetricValue -Pattern "MediaBitrateReceivedInKbps\.S0 \d+"
    blocky_percent = Get-LastMetricValue -Pattern "TimeInBlockyVideoPercentage \d+"
    freezes_per_min = Get-LastMetricValue -Pattern "NumberFreezesPerMinute \d+"
    harmonic_fps = Get-LastMetricValue -Pattern "HarmonicFrameRate \d+"
    input_rel = (New-RelativePath -BasePath $rootDir -TargetPath $inputYuvFullPath).Replace('\', '/')
    reference_rel = (New-RelativePath -BasePath $rootDir -TargetPath $referenceY4mFullPath).Replace('\', '/')
    output_video_rel = (New-RelativePath -BasePath $rootDir -TargetPath $outputVideoFullPath).Replace('\', '/')
    preview_rel = (New-RelativePath -BasePath $rootDir -TargetPath $previewFullPath).Replace('\', '/')
    receiver_log_rel = (New-RelativePath -BasePath $rootDir -TargetPath $receiverLogFullPath).Replace('\', '/')
    sender_log_rel = (New-RelativePath -BasePath $rootDir -TargetPath $senderLogFullPath).Replace('\', '/')
    frame_align_rel = (New-RelativePath -BasePath $rootDir -TargetPath $frameAlignCsvFullPath).Replace('\', '/')
    vmaf_rel = (New-RelativePath -BasePath $rootDir -TargetPath $finalVmafFullPath).Replace('\', '/')
}

[System.IO.File]::WriteAllText(
    $summaryJsonFullPath,
    ($summary | ConvertTo-Json -Depth 8),
    $utf8NoBom
)
$summary
