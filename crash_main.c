#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <dlfcn.h>
#include <signal.h>
#include <sys/utsname.h>
#include "app_config.h"

// Function pointer type for DLL functions
typedef void (*dll_function_t)(void);

void print_version() {
    struct utsname sys_info;
    uname(&sys_info);
    
    printf("Application: %s v%d.%d\n", APP_NAME, APP_VERSION_MAJOR, APP_VERSION_MINOR);
    printf("Publisher: %s\n", APP_PUBLISHER);
    printf("Platform: %s/%s\n", sys_info.sysname, sys_info.machine);
    printf("Purpose: %s\n", APP_PURPOSE);
}

void print_dll_version() {
    struct utsname sys_info;
    uname(&sys_info);
    
    printf("DLL: %s v%d.%d\n", DLL_NAME, DLL_VERSION_MAJOR, DLL_VERSION_MINOR);
    printf("Publisher: %s\n", DLL_PUBLISHER);
    printf("Platform: %s/%s\n", sys_info.sysname, sys_info.machine);
    printf("Purpose: %s\n", DLL_PURPOSE);
}

void access_violation() {
    printf("Causing access violation...\n");
    int *ptr = (int*)0x1;  // Invalid memory address
    *ptr = 42;  // This will cause a segmentation fault
}

void stack_overflow() {
    printf("Causing stack overflow...\n");
    char buffer[1024];
    memset(buffer, 'A', sizeof(buffer));
    stack_overflow();  // Recursive call to overflow stack
}

void divide_by_zero() {
    printf("Causing divide by zero...\n");
    int a = 1;
    int b = 0;
    int result = a / b;  // This will cause a floating point exception
    printf("Result: %d\n", result);
}

void invalid_function_call() {
    printf("Causing invalid function call...\n");
    void (*func)() = (void(*)())0x1;  // Invalid function pointer
    func();  // This will cause a segmentation fault
}

void call_dll_function(const char* func_name) {
    char dll_path[256];
    void *dll_handle;
    dll_function_t dll_func;
    char *error;
    
    // Construct DLL path based on platform
    #ifdef __APPLE__
        snprintf(dll_path, sizeof(dll_path), "./%s.dylib", DLL_NAME);
    #else
        snprintf(dll_path, sizeof(dll_path), "./%s.so", DLL_NAME);
    #endif
    
    printf("Loading DLL: %s\n", dll_path);
    
    dll_handle = dlopen(dll_path, RTLD_LAZY);
    if (!dll_handle) {
        printf("Error loading DLL: %s\n", dlerror());
        return;
    }
    
    dll_func = (dll_function_t)dlsym(dll_handle, func_name);
    if ((error = dlerror()) != NULL) {
        printf("Error finding function %s: %s\n", func_name, error);
        dlclose(dll_handle);
        return;
    }
    
    printf("Calling DLL function: %s\n", func_name);
    dll_func();
    
    dlclose(dll_handle);
}

void run_with_runtime(int runtime_minutes, const char* crash_type) {
    if (runtime_minutes > 0) {
        printf("%s: Running for %d minutes before %s...\n", APP_NAME, runtime_minutes, crash_type);
        printf("Application will crash at: ");
        fflush(stdout);
        
        // Print countdown every minute
        for (int i = runtime_minutes; i > 0; i--) {
            printf("%d minute(s) remaining...\n", i);
            fflush(stdout);
            sleep(60); // Sleep for 1 minute
        }
        
        printf("Time's up! Causing %s now...\n", crash_type);
        fflush(stdout);
    }
}

void print_usage(const char* program_name) {
    printf("Usage: %s [-runtime <minutes>] [command]\n", program_name);
    printf("\nParameters:\n");
    printf("  -runtime <minutes>  - Run for specified minutes before crashing\n");
    printf("\nCommands:\n");
    printf("  normal              - Run normally\n");
    printf("  access_violation    - Cause segmentation fault\n");
    printf("  stack_overflow      - Cause stack overflow\n");
    printf("  divide_by_zero      - Cause floating point exception\n");
    printf("  invalid_function    - Call invalid function pointer\n");
    printf("  dll_normal          - Call normal DLL function\n");
    printf("  dll_crash           - Call crashing DLL function\n");
    printf("  dll_access_violation - Call DLL function that causes access violation\n");
    printf("  dll_stack_overflow  - Call DLL function that causes stack overflow\n");
    printf("  dll_divide_by_zero  - Call DLL function that causes divide by zero\n");
    printf("  dll_invalid_function - Call DLL function that calls invalid function\n");
    printf("  version             - Show version information\n");
    printf("  dll_version         - Show DLL version information\n");
    printf("  -v                  - Show version information\n");
    printf("\nExamples:\n");
    printf("  %s access_violation\n", program_name);
    printf("  %s -runtime 5 access_violation\n", program_name);
    printf("  %s -runtime 10 dll_crash\n", program_name);
    printf("\n=== CRASH DETECTION INSTRUCTIONS ===\n");
    printf("\nAfter running a crash command, check these locations:\n");
    printf("\nWINDOWS:\n");
    printf("  Event Viewer: eventvwr.msc\n");
    printf("  PowerShell: Get-WinEvent -LogName Application | Where-Object {$_.Id -eq 1000}\n");
    printf("  PowerShell: Get-WinEvent -LogName Application | Where-Object {$_.Message -like '*%s*'}\n", APP_NAME);
    printf("\nMACOS:\n");
    printf("  Console.app: Open Console.app and search for '%s'\n", APP_NAME);
    printf("  Terminal: log show --predicate 'process == \"%s\"' --last 5m\n", APP_NAME);
    printf("  Crash Reports: ls ~/Library/Logs/DiagnosticReports/ | grep %s\n", APP_NAME);
    printf("\nLINUX:\n");
    printf("  System Logs: journalctl --since '5 minutes ago' | grep %s\n", APP_NAME);
    printf("  Kernel Logs: dmesg | grep %s\n", APP_NAME);
    printf("  Core Dumps: ls /var/crash/ | grep %s\n", APP_NAME);
    printf("  Core Dumps: ls ~/coredumps/ | grep %s\n", APP_NAME);
    printf("  Enable Core Dumps: ulimit -c unlimited\n");
    printf("  Analyze Core Dump: gdb %s core\n", APP_NAME);
    printf("\nFor more detailed instructions, see README.md\n");
}

int main(int argc, char *argv[]) {
    if (argc < 2) {
        print_usage(argv[0]);
        return 1;
    }
    
    // Parse runtime parameter
    int runtime_minutes = 0;
    int command_index = 1;
    
    if (argc >= 3 && strcmp(argv[1], "-runtime") == 0) {
        runtime_minutes = atoi(argv[2]);
        if (runtime_minutes < 0) {
            printf("Error: Runtime must be a positive number of minutes\n");
            return 1;
        }
        command_index = 3;
        if (argc < 4) {
            print_usage(argv[0]);
            return 1;
        }
    }
    
    const char* command = argv[command_index];
    
    if (strcmp(command, "version") == 0 || strcmp(command, "-v") == 0) {
        print_version();
        return 0;
    }
    
    if (strcmp(command, "dll_version") == 0) {
        print_dll_version();
        return 0;
    }
    
    if (strcmp(command, "normal") == 0) {
        printf("Test 1: Normal execution\n");
        printf("%s EXE: Running normally.\n", APP_NAME);
        return 0;
    }
    
    if (strcmp(command, "access_violation") == 0) {
        printf("Test 2: Access violation\n");
        run_with_runtime(runtime_minutes, "access violation");
        printf("%s EXE: About to cause access violation...\n", APP_NAME);
        access_violation();
    }
    
    if (strcmp(command, "stack_overflow") == 0) {
        printf("Test 3: Stack overflow\n");
        run_with_runtime(runtime_minutes, "stack overflow");
        printf("%s EXE: About to cause stack overflow...\n", APP_NAME);
        stack_overflow();
    }
    
    if (strcmp(command, "divide_by_zero") == 0) {
        printf("Test 4: Divide by zero\n");
        run_with_runtime(runtime_minutes, "divide by zero");
        printf("%s EXE: About to cause divide by zero...\n", APP_NAME);
        divide_by_zero();
    }
    
    if (strcmp(command, "invalid_function") == 0) {
        printf("Test 5: Invalid function call\n");
        run_with_runtime(runtime_minutes, "invalid function call");
        printf("%s EXE: About to call invalid function...\n", APP_NAME);
        invalid_function_call();
    }
    
    if (strcmp(command, "dll_normal") == 0) {
        printf("Test 6: Calling normal DLL function\n");
        call_dll_function("NormalFunction");
    }
    
    if (strcmp(command, "dll_crash") == 0) {
        printf("Test 7: Calling crashing DLL function\n");
        run_with_runtime(runtime_minutes, "DLL crash");
        call_dll_function("CrashFunction");
    }
    
    if (strcmp(command, "dll_access_violation") == 0) {
        printf("Test 8: Calling DLL function that causes access violation\n");
        run_with_runtime(runtime_minutes, "DLL access violation");
        call_dll_function("AccessViolationFunction");
    }
    
    if (strcmp(command, "dll_stack_overflow") == 0) {
        printf("Test 9: Calling DLL function that causes stack overflow\n");
        run_with_runtime(runtime_minutes, "DLL stack overflow");
        call_dll_function("StackOverflowFunction");
    }
    
    if (strcmp(command, "dll_divide_by_zero") == 0) {
        printf("Test 10: Calling DLL function that causes divide by zero\n");
        run_with_runtime(runtime_minutes, "DLL divide by zero");
        call_dll_function("DivideByZeroFunction");
    }
    
    if (strcmp(command, "dll_invalid_function") == 0) {
        printf("Test 11: Calling DLL function that calls invalid function\n");
        run_with_runtime(runtime_minutes, "DLL invalid function call");
        call_dll_function("InvalidFunctionCall");
    }
    
    return 0;
}

// "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942
