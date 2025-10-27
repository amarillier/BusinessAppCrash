#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/utsname.h>
#include "app_config.h"

void NormalFunction() {
    printf("%s DLL: Normal function executed.\n", DLL_NAME);
}

void CrashFunction() {
    printf("%s DLL: About to crash...\n", DLL_NAME);
    // Cause a segmentation fault
    int *ptr = (int*)0x1;
    *ptr = 42;
}

void AccessViolationFunction() {
    printf("%s DLL: About to cause access violation...\n", DLL_NAME);
    // Access invalid memory
    char *ptr = (char*)0x1;
    *ptr = 'A';
}

void StackOverflowFunction() {
    printf("%s DLL: About to cause stack overflow...\n", DLL_NAME);
    // Cause stack overflow
    char buffer[1024];
    memset(buffer, 'A', sizeof(buffer));
    StackOverflowFunction();  // Recursive call
}

void DivideByZeroFunction() {
    printf("%s DLL: About to cause divide by zero...\n", DLL_NAME);
    // Cause divide by zero
    int a = 1;
    int b = 0;
    int result = a / b;
    printf("Result: %d\n", result);
}

void InvalidFunctionCall() {
    printf("%s DLL: About to call invalid function...\n", DLL_NAME);
    // Call invalid function pointer
    void (*func)() = (void(*)())0x1;
    func();
}

void VersionInfo() {
    struct utsname sys_info;
    uname(&sys_info);
    
    printf("DLL: %s v%d.%d\n", DLL_NAME, DLL_VERSION_MAJOR, DLL_VERSION_MINOR);
    printf("Publisher: %s\n", DLL_PUBLISHER);
    printf("Platform: %s/%s\n", sys_info.sysname, sys_info.machine);
    printf("Purpose: %s\n", DLL_PURPOSE);
}

// "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942
