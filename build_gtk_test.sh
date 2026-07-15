#!/usr/bin/env bash
# 构建并运行 GTK4 链接验证用例
# 用法: ./build_gtk_test.sh
# 需要在 MSYS2 MINGW64 终端中运行,或保证 C:\msys64\mingw64\bin 在 PATH 中

set -euo pipefail

cd "$(dirname "$0")"

# 确保能找到 GTK4 运行时 DLL
export PATH="/c/msys64/mingw64/bin:$PATH"

echo "=== 编译 Cavvy 函数指针 -> GTK 桥接 shim ==="
gcc -c src/gtk_signal_shim.c -o src/gtk_signal_shim.o $(pkgconf --cflags gtk4)
ar rcs src/libgtkshim.a src/gtk_signal_shim.o

echo "=== 构建 test_gtk_window ==="
cayc tests/test_gtk_window.cay target/test_gtk_window.exe \
    -I"src" \
    -L"src" -L"C:/msys64/mingw64/lib" \
    -lgtkshim \
    -lgtk-4 -lpangowin32-1.0 -lpangocairo-1.0 -lpango-1.0 -lharfbuzz \
    -lgdk_pixbuf-2.0 -lcairo-gobject -lcairo -lvulkan-1 -lgraphene-1.0 \
    -lgio-2.0 -lgobject-2.0 -lglib-2.0 -lintl

echo "=== 运行 ==="
./target/test_gtk_window.exe
