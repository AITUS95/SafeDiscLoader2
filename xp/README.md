# SafeDiscLoader2 – MinGW/clang builds (Windows XP SP3 and later)

Cross-compiled x86 builds of SafeDiscLoader2, including a build that runs on **Windows XP SP3**. The official binaries require Windows Vista or later.

| Build | Target | Notes |
|---|---|---|
| `xp` | Windows XP SP3 and later | Minimum OS 5.1, no SSE2, XP compatibility shim |
| `modern` | Windows Vista / 7 / 8 / 10 / 11 | Minimum OS 6.0 |

Both builds are 32-bit (SafeDisc games are 32-bit only) and statically linked, so no extra runtime is needed.

## Changes from upstream
- **kernelbase.dll fix**: `kernelbase.dll` does not exist on XP/Vista. The loader tried to hook `CreateFileA` at a NULL address, failed, and returned before enabling any hook, so the game still asked for the disc. It now hooks only `kernel32!CreateFileA` when `kernelbase.dll` is missing.
- `freopen_s` / `strcat_s` are not exported by XP's `msvcrt.dll`: MinGW builds use `freopen` / `strcat`. The MSVC build is unchanged.
- `xp/xpcompat.c`: `GetThreadId` (Vista+, imported by GCC 13's libgcc) reimplemented with `NtQueryInformationThread` (XP build only).
- `VersionInjector.cpp`: removed an unused `#include <iostream>` that pulled in Vista-only condition variables.
- Small changes so the code compiles with clang/MinGW: `LPVOID` casts for MinHook, `extern "C"` export wrappers, and a naked `HookCDCheck` with no C code inside.

## Using it on Windows XP
On XP, `version.dll` is a **KnownDLL**, so Windows always loads the copy in `system32` and ignores the one in the game folder. Either:
1. launch the game through `VersionInjector.exe`, or
2. import `XP-ExcludeVersionKnownDll.reg` (adds `version.dll` to `ExcludeFromKnownDlls`) and reboot. After that, `version.dll` next to the game executable works just like on modern Windows.

On Vista and later, usage is the same as upstream.

Tested: **The Movies** (SafeDisc 4.60.00) on Windows XP SP3.

## Building (Linux)
```bash
sudo apt install clang lld g++-mingw-w64-i686
./xp/build-xp.sh xp        # output in build-xp/dist/
./xp/build-xp.sh modern    # output in build-modern/dist/
```
