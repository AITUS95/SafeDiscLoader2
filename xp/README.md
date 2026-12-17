# SafeDiscLoader2 per Windows XP SP3 (x86)

Build di SafeDiscLoader2 che gira su Windows XP SP3 a 32 bit. I binari ufficiali richiedono Vista o successivi.

## Modifiche rispetto all'upstream
- **Bug kernelbase.dll**: su XP/Vista `kernelbase.dll` non esiste. Il loader tentava di agganciare `CreateFileA` a un indirizzo NULL, falliva e usciva prima di attivare gli hook, quindi il gioco chiedeva il disco. Ora, se `kernelbase.dll` manca, viene agganciata solo la `CreateFileA` di `kernel32`.
- `freopen_s` / `strcat_s` non esistono nel `msvcrt.dll` di XP: con MinGW si usano `freopen` / `strcat`. La build MSVC resta invariata.
- `xp/xpcompat.c`: `GetThreadId` (Vista+, importata dalla libgcc di GCC 13) reimplementata con `NtQueryInformationThread`.
- `VersionInjector.cpp`: rimosso `#include <iostream>`, inutilizzato, che portava con sé le Condition Variable (Vista+).
- Piccoli adattamenti per compilare con clang/MinGW (cast verso `LPVOID` per MinHook, wrapper `extern "C"`, `HookCDCheck` naked senza codice C al suo interno).

## Uso su XP
Su XP `version.dll` è una **KnownDLL**: Windows carica sempre quella di `system32` e ignora la copia nella cartella del gioco. Due modi per aggirarlo:
1. Avviare il gioco tramite `VersionInjector.exe`.
2. Importare `XP-ExcludeVersionKnownDll.reg` (aggiunge `version.dll` a `ExcludeFromKnownDlls`) e riavviare. Dopo, basta copiare `version.dll` accanto all'eseguibile del gioco, come sui Windows recenti.

Testato: **The Movies** (SafeDisc 4.60.00) su Windows XP SP3.

## Compilazione (Linux)
```bash
sudo apt install clang lld g++-mingw-w64-i686
./xp/build-xp.sh      # output in build-xp/dist/
```
