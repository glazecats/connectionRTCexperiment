param(
    [string]$SourceRoot = "_src\AlphaRTC",
    [string]$CompileImage = "alphartc-compile:pyinfer-fix",
    [string]$ReleaseImage = "alphartc:pyinfer-fix"
)

$ErrorActionPreference = "Stop"

$sourcePath = (Resolve-Path -LiteralPath $SourceRoot).Path
$dockerSourcePath = $sourcePath -replace "\\", "/"

Write-Host "Building compile image: $CompileImage"
docker build `
    (Join-Path $sourcePath "dockers") `
    --build-arg UID=1000 `
    --build-arg GUID=1000 `
    -f (Join-Path $sourcePath "dockers\Dockerfile.compile") `
    -t $CompileImage

Write-Host "Compiling peerconnection_serverless from patched source"
docker run --rm `
    -v "${dockerSourcePath}:/app/AlphaRTC" `
    -w /app/AlphaRTC `
    $CompileImage `
    sh -lc "git config --global --add safe.directory /app/AlphaRTC && rm -f .git/index.lock && gclient sync && if [ -d src ]; then mv -fvn src/* . && rm -rf src; fi && gn gen out/Default --args='is_debug=false' && /usr/bin/ninja -C out/Default peerconnection_serverless && mkdir -p target/lib target/bin target/pylib && cp modules/third_party/onnxinfer/lib/*.so target/lib/ && cp modules/third_party/onnxinfer/lib/*.so.* target/lib/ && cp out/Default/peerconnection_serverless target/bin/peerconnection_serverless.origin && cp examples/peerconnection/serverless/peerconnection_serverless target/bin/ && sed -i 's/\r$//' target/bin/peerconnection_serverless && cp modules/third_party/cmdinfer/*.py target/pylib/ && find target/pylib -name '*.py' -exec sed -i 's/\r$//' {} \;"

Write-Host "Building release image: $ReleaseImage"
docker build `
    (Join-Path $sourcePath "target") `
    -f (Join-Path $sourcePath "dockers\Dockerfile.release") `
    -t $ReleaseImage

Write-Host "Built $ReleaseImage"
