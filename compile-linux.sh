#!/bin/bash
# Compile BusinessAppCrash for Linux (AMD64 and ARM64)

set -e  # Exit on error

echo "Compiling JitterBug for Linux..."

# Create bin directory if it doesn't exist
mkdir -p bin

# cleanup any existing binaries
rm -f bin/*

# C compilation (real crashes)
echo ""
echo "=== Building C executables (real crashes) ==="
# Build C wrapper for shared library version checking
echo "Building shared library version checker..."
gcc -o bin/lib_version lib_version.c -ldl
if [ $? -eq 0 ]; then
    echo "✓ lib_version built successfully"
else
    echo "⚠️ Failed to build lib_version (requires gcc and libdl)"
fi

# Build C crash executables and shared libraries
echo "Building C crash executables and shared libraries..."
# Extract app names from configuration
APP_NAME=$(grep "APP_NAME" app_config.h | cut -d'"' -f2)
DLL_NAME=$(grep "DLL_NAME" app_config.h | cut -d'"' -f2)

echo "Compiling C-based Crash Test for Linux..."

# Compile main executable
echo "Building Linux C crash executable..."
gcc -o bin/${APP_NAME}-linux crash_main.c -ldl

# Compile shared library
echo "Building Linux C shared library..."
gcc -shared -fPIC -o bin/${DLL_NAME}.so crash_dll.c

echo "✓ Linux C compilation complete!"
echo "Files created in bin/ directory:"
echo "- Executable: bin/${APP_NAME}-linux"
echo "- Shared library: bin/${DLL_NAME}.so"

echo "✓ Build complete!"
echo "Executables:"
ls -lh bin/JitterBug-linux*
echo "Shared libraries:"
ls -lh bin/JitterCore.so*
echo "Version checker:"
ls -lh bin/lib_version

# "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942
