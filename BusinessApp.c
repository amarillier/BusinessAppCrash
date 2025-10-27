#include <stdio.h>
#include <windows.h>
#include <winevt.h>
#include <string.h>
#include <intrin.h>
#include "app_config.h"

// Function to get the executable name without path and extension
char* getExecutableName() {
    static char execName[256];
    char fullPath[512];
    DWORD pathLen = GetModuleFileNameA(NULL, fullPath, sizeof(fullPath));
    
    if (pathLen == 0) {
        strcpy(execName, APP_NAME); // Fallback to APP_NAME
        return execName;
    }
    
    // Find the last backslash or forward slash
    char* lastSlash = strrchr(fullPath, '\\');
    if (!lastSlash) {
        lastSlash = strrchr(fullPath, '/');
    }
    
    if (lastSlash) {
        strcpy(execName, lastSlash + 1);
    } else {
        strcpy(execName, fullPath);
    }
    
    // Remove .exe extension if present
    char* ext = strrchr(execName, '.');
    if (ext && strcmp(ext, ".exe") == 0) {
        *ext = '\0';
    }
    
    return execName;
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
    HANDLE hEventLog = RegisterEventSourceA(NULL, APP_NAME);
    if (hEventLog != NULL) {
        char message[512];
        snprintf(message, sizeof(message), 
                "%s v%d.%d - Publisher: %s - Build: %s %s - Crash Type: %s", 
                APP_NAME, APP_VERSION_MAJOR, APP_VERSION_MINOR, APP_PUBLISHER, 
                BUILD_DATE, BUILD_TIME, crashType);
        
        const char* strings[] = { message };
        ReportEventA(hEventLog, EVENTLOG_ERROR_TYPE, 0, 1000, NULL, 1, 0, strings, NULL);
        DeregisterEventSource(hEventLog);
    }
}

// Main program crash functions
void mainAccessViolation() {
    printf("Main: Access violation (writing to invalid memory)\n");
    printf("Main: %s v%d.%d - Publisher: %s - Build: %s %s\n", 
           getExecutableName(), APP_VERSION_MAJOR, APP_VERSION_MINOR, APP_PUBLISHER, __DATE__, __TIME__);
    writeVersionToEventLog("Access Violation");
    int* ptr = (int*)0x1;  // Invalid memory address
    *ptr = 0xDEADBEEF;     // This will cause access violation
}

void mainStackOverflow(int depth) {
    if (depth % 1000 == 0) {
        printf("Main: Stack overflow - depth %d\n", depth);
        printf("Main: %s v%d.%d - Publisher: %s - Build: %s %s\n", 
               APP_NAME, APP_VERSION_MAJOR, APP_VERSION_MINOR, APP_PUBLISHER, __DATE__, __TIME__);
        if (depth == 0) {
            writeVersionToEventLog("Stack Overflow");
        }
    }
    char buffer[1024 * 1024];  // Large stack allocation
    memset(buffer, 0, sizeof(buffer));
    mainStackOverflow(depth + 1);  // Recursive call to cause stack overflow
}

void mainDivideByZero() {
    printf("Main: Divide by zero\n");
    printf("Main: %s v%d.%d - Publisher: %s - Build: %s %s\n", 
           getExecutableName(), APP_VERSION_MAJOR, APP_VERSION_MINOR, APP_PUBLISHER, __DATE__, __TIME__);
    writeVersionToEventLog("Divide by Zero");
    int zero = 0;
    int result = 1 / zero;  // This will cause divide by zero
    printf("Result: %d\n", result);
}

void mainTrueCrash() {
    printf("Main: True crash (calling invalid function)\n");
    printf("Main: %s v%d.%d - Publisher: %s - Build: %s %s\n", 
           getExecutableName(), APP_VERSION_MAJOR, APP_VERSION_MINOR, APP_PUBLISHER, __DATE__, __TIME__);
    writeVersionToEventLog("True Crash");
    void (*invalid_func)() = (void(*)())0x1;  // Invalid function pointer
    invalid_func();  // This will definitely crash
}


// Function to run with runtime delay
void run_with_runtime(int runtime_minutes, void (*crash_function)(void)) {
    if (runtime_minutes > 0) {
        printf("Running for %d minutes before crash...\n", runtime_minutes);
        Sleep(runtime_minutes * 60 * 1000); // Sleep in milliseconds
    }
    crash_function();
}

// Function to run DLL calls with runtime delay
void run_dll_with_runtime(int runtime_minutes, void (*dll_function)(HMODULE), HMODULE hDll) {
    if (runtime_minutes > 0) {
        printf("Running for %d minutes before crash...\n", runtime_minutes);
        Sleep(runtime_minutes * 60 * 1000); // Sleep in milliseconds
    }
    dll_function(hDll);
}

// Wrapper for mainStackOverflow
void mainStackOverflowWrapper() {
    mainStackOverflow(0);
}

// Wrapper functions for DLL calls
void dllAccessViolationWrapper(HMODULE hDll) {
    void (*crashFunc)() = (void(*)())GetProcAddress(hDll, "DllAccessViolation");
    if (crashFunc != NULL) {
        crashFunc();
    } else {
        printf("Error: Could not find DllAccessViolation in DLL\n");
    }
}

void dllStackOverflowWrapper(HMODULE hDll) {
    void (*crashFunc)(int) = (void(*)(int))GetProcAddress(hDll, "DllStackOverflow");
    if (crashFunc != NULL) {
        crashFunc(0);
    } else {
        printf("Error: Could not find DllStackOverflow in DLL\n");
    }
}

void dllDivideByZeroWrapper(HMODULE hDll) {
    void (*crashFunc)() = (void(*)())GetProcAddress(hDll, "DllDivideByZero");
    if (crashFunc != NULL) {
        crashFunc();
    } else {
        printf("Error: Could not find DllDivideByZero in DLL\n");
    }
}

void dllTrueCrashWrapper(HMODULE hDll) {
    void (*crashFunc)() = (void(*)())GetProcAddress(hDll, "DllTrueCrash");
    if (crashFunc != NULL) {
        crashFunc();
    } else {
        printf("Error: Could not find DllTrueCrash in DLL\n");
    }
}

void dllNormalWrapper(HMODULE hDll) {
    void (*normalFunc)() = (void(*)())GetProcAddress(hDll, "DllNormal");
    if (normalFunc != NULL) {
        normalFunc();
    } else {
        printf("Error: Could not find DllNormal in DLL\n");
    }
}

void dllVersionWrapper(HMODULE hDll) {
    void (*versionFunc)() = (void(*)())GetProcAddress(hDll, "DllVersion");
    if (versionFunc != NULL) {
        versionFunc();
    } else {
        printf("Error: Could not find DllVersion in DLL\n");
    }
}

int main(int argc, char* argv[]) {
    int runtime_minutes = 0;
    int arg_index = 1;
    
    // Check for runtime parameter
    if (argc >= 3 && strcmp(argv[1], "-runtime") == 0) {
        runtime_minutes = atoi(argv[2]);
        if (runtime_minutes < 0) {
            printf("Error: Runtime minutes must be non-negative\n");
            return 1;
        }
        arg_index = 3; // Skip -runtime and minutes
    }
    
    // Check for version flag
    if (argc >= arg_index + 1 && (strcmp(argv[arg_index], "-v") == 0 || strcmp(argv[arg_index], "version") == 0)) {
        char* platform = getPlatformInfo();
        printf("%s v%d.%d\n", getExecutableName(), APP_VERSION_MAJOR, APP_VERSION_MINOR);
        printf("Publisher: %s\n", APP_PUBLISHER);
        printf("Purpose: %s\n", APP_PURPOSE);
        printf("Platform: C-based executable (%s)\n", platform);
        printf("Build: %s %s\n", BUILD_DATE, BUILD_TIME);
        return 0;
    }
    
    // Display version information
    printf("%s v%d.%d\n", getExecutableName(), APP_VERSION_MAJOR, APP_VERSION_MINOR);
    printf("Publisher: %s\n", APP_PUBLISHER);
    printf("Purpose: Generate Windows Event Log entries for crash testing\n\n");
    
    if (argc < arg_index + 1) {
        printf("Usage: %s [-runtime <minutes>] [main|dll] [crash_type] | %s -v\n", getExecutableName(), getExecutableName());
        printf("\nParameters:\n");
        printf("  -runtime <minutes>          # Run for specified minutes before crashing\n");
        printf("\nVersion info:\n");
        printf("  %s -v                       # Show version and exit\n", getExecutableName());
        printf("\nMain program crashes:\n");
        printf("  %s main access_violation    # Main program access violation\n", getExecutableName());
        printf("  %s main stack_overflow      # Main program stack overflow\n", getExecutableName());
        printf("  %s main divide_by_zero      # Main program divide by zero\n", getExecutableName());
        printf("  %s main true_crash          # Main program invalid function call\n", getExecutableName());
        printf("\nDLL crashes:\n");
        printf("  %s dll access_violation     # DLL access violation\n", getExecutableName());
        printf("  %s dll stack_overflow       # DLL stack overflow\n", getExecutableName());
        printf("  %s dll divide_by_zero       # DLL divide by zero\n", getExecutableName());
        printf("  %s dll true_crash           # DLL invalid function call\n", getExecutableName());
        printf("  %s dll normal               # DLL normal function (no crash)\n", getExecutableName());
        printf("  %s dll version              # DLL version info (no crash)\n", getExecutableName());
        printf("\nExamples:\n");
        printf("  %s main access_violation\n", getExecutableName());
        printf("  %s -runtime 5 main access_violation\n", getExecutableName());
        printf("  %s -runtime 10 dll stack_overflow\n", getExecutableName());
        printf("\nAll crash types will generate Windows Event Log entries (Event ID 1000)\n");
        return 1;
    }
    
    char* crash_location = argv[arg_index];  // "main" or "dll"
    char* crash_type = argv[arg_index + 1];  // crash type
    
    if (argc < arg_index + 2) {
        printf("Error: Missing crash type\n");
        printf("Usage: %s [-runtime <minutes>] [main|dll] [crash_type]\n", getExecutableName());
        return 1;
    }
    
    if (strcmp(crash_location, "main") == 0) {
        // Main program crashes
        if (strcmp(crash_type, "access_violation") == 0) {
            run_with_runtime(runtime_minutes, mainAccessViolation);
        }
        else if (strcmp(crash_type, "stack_overflow") == 0) {
            run_with_runtime(runtime_minutes, mainStackOverflowWrapper);
        }
        else if (strcmp(crash_type, "divide_by_zero") == 0) {
            run_with_runtime(runtime_minutes, mainDivideByZero);
        }
        else if (strcmp(crash_type, "true_crash") == 0) {
            run_with_runtime(runtime_minutes, mainTrueCrash);
        }
        else {
            printf("Unknown main crash type: %s\n", crash_type);
            printf("Valid types: access_violation, stack_overflow, divide_by_zero, true_crash\n");
            return 1;
        }
    }
    else if (strcmp(crash_location, "dll") == 0) {
        // DLL crashes
        char dllName[256];
        snprintf(dllName, sizeof(dllName), "%s.dll", DLL_NAME);
        HMODULE hDll = LoadLibraryA(dllName);
        if (hDll == NULL) {
            printf("Error: Could not load %s\n", dllName);
            printf("Make sure %s is in the same directory as this executable\n", dllName);
            return 1;
        }
        
        printf("DLL loaded successfully\n");
        
        if (strcmp(crash_type, "access_violation") == 0) {
            run_dll_with_runtime(runtime_minutes, dllAccessViolationWrapper, hDll);
        }
        else if (strcmp(crash_type, "stack_overflow") == 0) {
            run_dll_with_runtime(runtime_minutes, dllStackOverflowWrapper, hDll);
        }
        else if (strcmp(crash_type, "divide_by_zero") == 0) {
            run_dll_with_runtime(runtime_minutes, dllDivideByZeroWrapper, hDll);
        }
        else if (strcmp(crash_type, "true_crash") == 0) {
            run_dll_with_runtime(runtime_minutes, dllTrueCrashWrapper, hDll);
        }
        else if (strcmp(crash_type, "normal") == 0) {
            run_dll_with_runtime(runtime_minutes, dllNormalWrapper, hDll);
        }
        else if (strcmp(crash_type, "version") == 0 || strcmp(crash_type, "-v") == 0) {
            run_dll_with_runtime(runtime_minutes, dllVersionWrapper, hDll);
        }
        else {
            printf("Unknown DLL crash type: %s\n", crash_type);
            printf("Valid types: access_violation, stack_overflow, divide_by_zero, true_crash, normal, version\n");
            FreeLibrary(hDll);
            return 1;
        }
        
        // Free the DLL
        FreeLibrary(hDll);
        printf("DLL unloaded\n");
    }
    else {
        printf("Unknown crash location: %s (must be 'main' or 'dll')\n", crash_location);
        return 1;
    }
    
    return 0;
}

// "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942
