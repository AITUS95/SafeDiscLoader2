/* XP SP3 compatibility: GetThreadId() is Vista+, but GCC 13's libgcc (gthr-win32)
   imports it. Provide the import slot ourselves, implemented via NtQueryInformationThread. */
#include <windows.h>

typedef struct { LONG ExitStatus; PVOID TebBaseAddress; struct { HANDLE UniqueProcess; HANDLE UniqueThread; } ClientId;
                 ULONG_PTR AffinityMask; LONG Priority; LONG BasePriority; } XP_THREAD_BASIC_INFORMATION;
typedef LONG (NTAPI *NtQIT_t)(HANDLE, int, PVOID, ULONG, PULONG);

static DWORD WINAPI xp_GetThreadId(HANDLE h)
{
    static NtQIT_t p;
    XP_THREAD_BASIC_INFORMATION tbi;
    if (h == GetCurrentThread()) return GetCurrentThreadId();
    if (!p) p = (NtQIT_t)GetProcAddress(GetModuleHandleA("ntdll.dll"), "NtQueryInformationThread");
    if (p && p(h, 0 /*ThreadBasicInformation*/, &tbi, sizeof(tbi), NULL) >= 0)
        return (DWORD)(ULONG_PTR)tbi.ClientId.UniqueThread;
    SetLastError(ERROR_INVALID_HANDLE);
    return 0;
}
DWORD (WINAPI *xp_imp_GetThreadId)(HANDLE) __asm__("__imp__GetThreadId@4") = xp_GetThreadId;

