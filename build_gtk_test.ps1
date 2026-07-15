# 构建并运行 GTK4 链接验证用例
# 用法: .\build_gtk_test.ps1
# 需要安装 MSYS2 的 mingw64 GTK4 包,且 C:\msys64\mingw64\bin 在 PATH 中

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

# 确保能找到 GTK4 运行时 DLL
$env:Path = "C:\msys64\mingw64\bin;" + $env:Path

Write-Host "=== 编译 Cavvy 函数指针 -> GTK 桥接 shim ===" -ForegroundColor Cyan
$gtkCflags = (pkgconf --cflags gtk4) -split '\s+'
gcc -c src\gtk_signal_shim.c -o src\gtk_signal_shim.o @gtkCflags
ar rcs src\libgtkshim.a src\gtk_signal_shim.o

Write-Host "=== 构建 test_gtk_window ===" -ForegroundColor Cyan
$caycArgs = @(
    "tests\test_gtk_window.cay",
    "target\test_gtk_window.exe",
    "-Isrc",
    "-Lsrc",
    "-LC:/msys64/mingw64/lib",
    "-lgtkshim",
    "-lgtk-4", "-lpangowin32-1.0", "-lpangocairo-1.0", "-lpango-1.0", "-lharfbuzz",
    "-lgdk_pixbuf-2.0", "-lcairo-gobject", "-lcairo", "-lvulkan-1", "-lgraphene-1.0",
    "-lgio-2.0", "-lgobject-2.0", "-lglib-2.0", "-lintl"
)
& cayc @caycArgs

Write-Host "=== 运行 ===" -ForegroundColor Cyan
& .\target\test_gtk_window.exe
