#include <stdio.h>
#include <windows.h>
#include <winevt.h>
#include <string.h>
#include <intrin.h>
#include "app_config.h"

// Function to get the DLL name without path and extension
char* getDllName() {
    static char dllName[256];
    char fullPath[512];
    DWORD pathLen = GetModuleFileNameA(NULL, fullPath, sizeof(fullPath));
    
    if (pathLen == 0) {
        strcpy(dllName, DLL_NAME); // Fallback to DLL_NAME
        return dllName;
    }
    
    // Find the last backslash or forward slash
    char* lastSlash = strrchr(fullPath, '\\');
    if (!lastSlash) {
        lastSlash = strrchr(fullPath, '/');
    }
    
    if (lastSlash) {
        strcpy(dllName, lastSlash + 1);
    } else {
        strcpy(dllName, fullPath);
    }
    
    // Remove .dll extension if present
    char* ext = strrchr(dllName, '.');
    if (ext && strcmp(ext, ".dll") == 0) {
        *ext = '\0';
    }
    
    return dllName;
}

// Function to get platform information (OS and architecture)
char* getPlatformInfo() {
    static char platform[64];
    
    // Detect architecture
    char arch[16] = "unknown";
    SYSTEM_INFO si;
    GetNativeSystemInfo(&si);
    
    switch (si.wProcessorArchitecture) {
        case PROCESSOR_ARCHITECTURE_AMD64:
            strcpy(arch, "amd64");
            break;
        case PROCESSOR_ARCHITECTURE_ARM64:
            strcpy(arch, "arm64");
            break;
        case PROCESSOR_ARCHITECTURE_ARM:
            strcpy(arch, "arm");
            break;
        case PROCESSOR_ARCHITECTURE_INTEL:
            strcpy(arch, "x86");
            break;
        default:
            strcpy(arch, "unknown");
            break;
    }
    
    // Detect Windows version
    char os[16] = "windows";
    
    // Format: windows/architecture
    snprintf(platform, sizeof(platform), "%s/%s", os, arch);
    
    return platform;
}

// Function to write version info to Windows Event Log
void writeVersionToEventLog(const char* crashType) {
    HANDLE hEventLog = RegisterEventSourceA(NULL, DLL_NAME);
    if (hEventLog != NULL) {
        char message[512];
        snprintf(message, sizeof(message), 
                "%s v%d.%d - Publisher: %s - Build: %s %s - Crash Type: %s", 
                DLL_NAME, DLL_VERSION_MAJOR, DLL_VERSION_MINOR, DLL_PUBLISHER, 
                __DATE__, __TIME__, crashType);
        
        const char* strings[] = { message };
        ReportEventA(hEventLog, EVENTLOG_ERROR_TYPE, 0, 1000, NULL, 1, 0, strings, NULL);
        DeregisterEventSource(hEventLog);
    }
}

// DLL crash functions
__declspec(dllexport) void DllAccessViolation() {
    printf("DLL: Access violation (writing to invalid memory)\n");
    printf("DLL: %s v%d.%d - Publisher: %s - Build: %s %s\n", 
           getDllName(), DLL_VERSION_MAJOR, DLL_VERSION_MINOR, DLL_PUBLISHER, __DATE__, __TIME__);
    writeVersionToEventLog("DLL Access Violation");
    int* ptr = (int*)0x1;  // Invalid memory address
    *ptr = 0xDEADBEEF;     // This will cause access violation
}

__declspec(dllexport) void DllStackOverflow(int depth) {
    if (depth % 1000 == 0) {
        printf("DLL: Stack overflow - depth %d\n", depth);
        printf("DLL: %s v%d.%d - Publisher: %s - Build: %s %s\n", 
               DLL_NAME, DLL_VERSION_MAJOR, DLL_VERSION_MINOR, DLL_PUBLISHER, __DATE__, __TIME__);
        if (depth == 0) {
            writeVersionToEventLog("DLL Stack Overflow");
        }
    }
    char buffer[1024 * 1024];  // Large stack allocation
    memset(buffer, 0, sizeof(buffer));
    DllStackOverflow(depth + 1);  // Recursive call to cause stack overflow
}

__declspec(dllexport) void DllDivideByZero() {
    printf("DLL: Divide by zero\n");
    printf("DLL: %s v%d.%d - Publisher: %s - Build: %s %s\n", 
           getDllName(), DLL_VERSION_MAJOR, DLL_VERSION_MINOR, DLL_PUBLISHER, __DATE__, __TIME__);
    writeVersionToEventLog("DLL Divide by Zero");
    int zero = 0;
    int result = 1 / zero;  // This will cause divide by zero
    printf("Result: %d\n", result);
}

__declspec(dllexport) void DllTrueCrash() {
    printf("DLL: True crash (calling invalid function)\n");
    printf("DLL: %s v%d.%d - Publisher: %s - Build: %s %s\n", 
           getDllName(), DLL_VERSION_MAJOR, DLL_VERSION_MINOR, DLL_PUBLISHER, __DATE__, __TIME__);
    writeVersionToEventLog("DLL True Crash");
    void (*invalid_func)() = (void(*)())0x1;  // Invalid function pointer
    invalid_func();  // This will definitely crash
}

__declspec(dllexport) void DllNormalFunction() {
    printf("DLL: Normal function executed successfully\n");
}

__declspec(dllexport) void DllVersionInfo() {
    char* platform = getPlatformInfo();
    printf("DLL: %s v%d.%d\n", getDllName(), DLL_VERSION_MAJOR, DLL_VERSION_MINOR);
    printf("DLL Publisher: %s\n", DLL_PUBLISHER);
    printf("DLL Purpose: Generate Windows Event Log entries for crash testing\n");
    printf("DLL Platform: C-based DLL (%s)\n", platform);
    printf("DLL Build: %s %s\n", __DATE__, __TIME__);
}

// DLL entry point
BOOL APIENTRY DllMain(HMODULE hModule, DWORD ul_reason_for_call, LPVOID lpReserved) {
    switch (ul_reason_for_call) {
        case DLL_PROCESS_ATTACH:
            printf("DLL: Process attached\n");
            break;
        case DLL_THREAD_ATTACH:
            printf("DLL: Thread attached\n");
            break;
        case DLL_THREAD_DETACH:
            printf("DLL: Thread detached\n");
            break;
        case DLL_PROCESS_DETACH:
            printf("DLL: Process detached\n");
            break;
    }
    return TRUE;
}

// "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942
