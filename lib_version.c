#include <stdio.h>
#include <dlfcn.h>
#include <stdlib.h>
#include <string.h>

#ifdef __APPLE__
#define LIB_EXT ".dylib"
#else
#define LIB_EXT ".so"
#endif

int main(int argc, char* argv[]) {
    if (argc < 2) {
        printf("Usage: %s [lib_path] [-v]\n", argv[0]);
        printf("Example: %s ./bin/BusinessApp.dylib -v\n", argv[0]);
        return 1;
    }
    
    const char* lib_path = argv[1];
    const char* command = (argc > 2) ? argv[2] : "-v";
    
    // Load the shared library
    void* handle = dlopen(lib_path, RTLD_LAZY);
    if (!handle) {
        fprintf(stderr, "Error loading library %s: %s\n", lib_path, dlerror());
        return 1;
    }
    
    // Get the VersionInfo function
    void (*VersionInfo)(void) = dlsym(handle, "VersionInfo");
    if (!VersionInfo) {
        fprintf(stderr, "Error finding VersionInfo function: %s\n", dlerror());
        dlclose(handle);
        return 1;
    }
    
    // Call the version function
    if (strcmp(command, "-v") == 0) {
        printf("Loading shared library: %s\n", lib_path);
        VersionInfo();
    } else {
        printf("Unknown command: %s\n", command);
        printf("Available commands: -v (version)\n");
    }
    
    // Clean up
    dlclose(handle);
    return 0;
}

// "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942
