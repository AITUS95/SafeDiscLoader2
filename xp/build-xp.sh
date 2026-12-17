#!/bin/bash
# Cross-compile SafeDiscLoader2 (x86) from Linux.
#   ./xp/build-xp.sh [xp|modern]
#     xp     (default) Windows XP SP3 and later
#     modern Windows Vista / 7 / 8 / 10 / 11
# Requires: clang/lld (MSVC-style __asm blocks), mingw-w64 i686 (g++-mingw-w64-i686, binutils), iconv.
# Output: build-<target>/dist/version.dll, build-<target>/dist/VersionInjector.exe
set -e
TARGET="${1:-xp}"
case "$TARGET" in
  xp)     WINNT=0x0501; OSVER=5; OSMIN=1; CPU="-march=i686 -mno-sse2"; COMPAT=1 ;;
  modern) WINNT=0x0600; OSVER=6; OSMIN=0; CPU="-march=pentium4";     COMPAT=0 ;;
  *) echo "usage: $0 [xp|modern]" >&2; exit 1 ;;
esac
R="$(cd "$(dirname "$0")/.." && pwd)"
O="$R/build-$TARGET"; rm -rf "$O"; mkdir -p "$O/dll" "$O/inj" "$O/dist" "$O/shim"
# Sources use mixed-case includes (Windows is case-insensitive)
ln -sf /usr/i686-w64-mingw32/include/windows.h "$O/shim/Windows.h"
ln -sf "$R/src/Config.h" "$O/shim/config.h"
ln -sf "$R/src/Utils.h"  "$O/shim/utils.h"

CC="clang --target=i686-w64-mingw32"
CXX="clang++ --target=i686-w64-mingw32"
COMMON="-O2 $CPU -D__kernel_entry= -DWIN32 -DNDEBUG -D_WIN32_WINNT=$WINNT -DWINVER=$WINNT -I$O/shim -I$R/src -w"
CXXF="$COMMON -std=c++17 -fms-extensions -fasm-blocks -fdeclspec"
LDF="-fuse-ld=lld -static -static-libgcc -static-libstdc++ -Wl,--major-os-version,$OSVER,--minor-os-version,$OSMIN -Wl,--subsystem,windows:$OSVER.0$OSMIN -lpsapi -s"

cd "$R"
# version.dll
for f in src/*.cpp src/minhook/*.cpp src/minhook/hde/*.cpp; do $CXX $CXXF -D_WINDOWS -D_USRDLL -c "$f" -o "$O/dll/$(basename "$f").o"; done
$CC $COMMON -c src/tiny-json.c -o "$O/dll/tiny-json.o"
# XP only: GetThreadId shim (Vista+ API imported by GCC 13 libgcc)
XPC=""
if [ $COMPAT = 1 ]; then $CC $COMMON -c xp/xpcompat.c -o "$O/xpcompat.o"; XPC="$O/xpcompat.o"; fi
iconv -f utf-16 -t utf-8 version-proxy.rc | sed 's/^\xEF\xBB\xBF//' > "$O/version-proxy.rc"
i686-w64-mingw32-windres -I"$R" -O coff "$O/version-proxy.rc" "$O/dll/res.o"
$CXX -shared -o "$O/dist/version.dll" $XPC "$O"/dll/*.o src/version.def $LDF

# VersionInjector.exe
for f in src/Config.cpp src/Utils.cpp VersionInjector/VersionInjector.cpp; do $CXX $CXXF -D_CONSOLE -c "$f" -o "$O/inj/$(basename "$f").o"; done
$CC $COMMON -c src/tiny-json.c -o "$O/inj/tiny-json.o"
iconv -f utf-16 -t utf-8 VersionInjector/VersionInjector.rc | sed 's/^\xEF\xBB\xBF//; s#"C:\\\\Development\\\\version-safedisc\\\\SafeDiscLoaderIcon.ico"#"'"$R"'/SafeDiscLoaderIcon.ico"#' > "$O/VersionInjector.rc"
i686-w64-mingw32-windres -I"$R/VersionInjector" -O coff "$O/VersionInjector.rc" "$O/inj/res.o"
$CXX -o "$O/dist/VersionInjector.exe" $XPC "$O"/inj/*.o $LDF -mwindows

ls -la "$O/dist"
