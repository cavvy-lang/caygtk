# copy_runtime_dlls.ps1 - 把 exe 依赖的 MSYS2 DLL 复制到 exe 同目录
# 用法: .\copy_runtime_dlls.ps1 .\target\test_gtk_window.exe

param(
    [Parameter(Mandatory = $true)]
    [string]$ExePath
)

$ErrorActionPreference = "Stop"

$exe = Resolve-Path $ExePath
$outDir = Split-Path -Parent $exe
$msysBin = "C:\msys64\mingw64\bin"

if (-not (Test-Path $msysBin)) {
    throw "找不到 MSYS2 mingw64 bin 目录: $msysBin"
}

# 用 MSYS2 的 ldd 解析依赖
$env:Path = "$msysBin;" + $env:Path
$lddOutput = bash -lc "ldd '$($exe -replace '\\', '/')'" 2>$null

$systemRoots = @(
    "C:\Windows\System32",
    "C:\Windows\SysWOW64",
    "C:\Windows",
    $outDir
)

$copied = 0
foreach ($line in $lddOutput) {
    # ldd 输出形如:  libfoo.dll => /c/msys64/mingw64/bin/libfoo.dll (0x...)
    if ($line -notmatch '=>\s+(/c/msys64/\S+/([^/]+\.dll))') { continue }
    $srcUnix = $matches[1]
    $dllName = $matches[2]
    $src = $srcUnix -replace '^/c/', 'C:\' -replace '/', '\'

    $isSystem = $systemRoots | Where-Object { $src.StartsWith($_, [System.StringComparison]::OrdinalIgnoreCase) }
    if ($isSystem) { continue }

    $dst = Join-Path $outDir $dllName
    if (Test-Path $dst) {
        # 比较修改时间,只复制更新的
        if ((Get-Item $src).LastWriteTime -le (Get-Item $dst).LastWriteTime) { continue }
    }
    Copy-Item -Path $src -Destination $dst -Force
    Write-Host "复制: $dllName"
    $copied++
}

Write-Host "完成,共复制 $copied 个 DLL 到 $outDir"
