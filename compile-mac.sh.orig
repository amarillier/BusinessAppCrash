#!/bin/bash
# Compile C-based Crash Test for macOS
# This will generate true system crashes that create crash reports and system logs

# Extract app names from configuration
APP_NAME=$(grep "APP_NAME" app_config.h | cut -d'"' -f2)
DLL_NAME=$(grep "DLL_NAME" app_config.h | cut -d'"' -f2)

echo "Compiling C-based Crash Test for macOS..."

# Create bin directory if it doesn't exist
mkdir -p bin

# Clean up any existing binaries
rm -f bin/*-mac bin/*.dylib

# Compile main executable for both architectures
echo "Building macOS C crash executable (Universal Binary)..."

# Compile for ARM64 (Apple Silicon)
echo "  Compiling for ARM64 (Apple Silicon)..."
gcc -arch arm64 -o bin/${APP_NAME}-mac-arm64 crash_main.c -ldl 2>&1 | echo "    ARM64 compilation..."

# Compile for x86_64 (Intel)
echo "  Compiling for x86_64 (Intel)..."
gcc -arch x86_64 -o bin/${APP_NAME}-mac-x86_64 crash_main.c -ldl 2>&1 | echo "    x86_64 compilation..."

# Create universal binary
echo "  Creating universal binary..."
lipo -create bin/${APP_NAME}-mac-arm64 bin/${APP_NAME}-mac-x86_64 -output bin/${APP_NAME}-mac

# Compile shared library for both architectures
echo "Building macOS C shared library (Universal Binary)..."

# Compile DLL for ARM64
echo "  Compiling DLL for ARM64..."
gcc -arch arm64 -shared -fPIC -o bin/${DLL_NAME}-arm64.dylib crash_dll.c 2>&1 | echo "    ARM64 DLL compilation..."

# Compile DLL for x86_64
echo "  Compiling DLL for x86_64..."
gcc -arch x86_64 -shared -fPIC -o bin/${DLL_NAME}-x86_64.dylib crash_dll.c 2>&1 | echo "    x86_64 DLL compilation..."

# Create universal DLL
echo "  Creating universal DLL..."
lipo -create bin/${DLL_NAME}-arm64.dylib bin/${DLL_NAME}-x86_64.dylib -output bin/${DLL_NAME}.dylib

# Clean up architecture-specific files
rm -f bin/${APP_NAME}-mac-arm64 bin/${APP_NAME}-mac-x86_64
rm -f bin/${DLL_NAME}-arm64.dylib bin/${DLL_NAME}-x86_64.dylib

# Make sure binaries are executable
chmod +x bin/${APP_NAME}-mac
chmod +x bin/${DLL_NAME}.dylib

echo "✓ macOS C compilation complete!"
echo "Files created in bin/ directory:"
echo "- Executable: bin/${APP_NAME}-mac"
echo "- Shared library: bin/${DLL_NAME}.dylib"
echo ""
echo "Usage examples:"
echo "  ./bin/${APP_NAME}-mac normal"
echo "  ./bin/${APP_NAME}-mac access_violation"
echo "  ./bin/${APP_NAME}-mac stack_overflow"
echo "  ./bin/${APP_NAME}-mac divide_by_zero"
echo "  ./bin/${APP_NAME}-mac dll_normal"
echo "  ./bin/${APP_NAME}-mac dll_crash"
echo "  ./bin/${APP_NAME}-mac version"
echo "  ./bin/${APP_NAME}-mac dll_version"

# "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942
