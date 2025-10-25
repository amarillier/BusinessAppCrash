#!/bin/bash
# Sync BusinessAppCrash to Windows via mounted share and auto-compile C version

set -e  # Exit on error

# Check if this is a sync-back operation
if [ "$1" = "sync-back" ]; then
    SYNC_BACK_ONLY=true
else
    SYNC_BACK_ONLY=false
fi

# mount the Windows share if not already mounted
if ! mount | grep "AllanMWin"
then
    echo "Not mounted, mounting"
    mount -t smbfs //allanm@allanm.marillier.local/AllanMWin ~/AllanMWin
fi

# Configuration - ADJUST THESE PATHS
WINDOWS_SHARE="$HOME/AllanMWin/Allan/Source/go/BusinessAppCrash"  # Mounted Windows share path
WINDOWS_HOST="192.168.1.9"  # Your Windows machine IP (for PowerShell remoting)
WINDOWS_USER="allan"   # Windows username

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

if [ "$SYNC_BACK_ONLY" = false ]; then
    echo -e "${BLUE}=== Syncing BusinessAppCrash to Windows ===${NC}"

    # Check if Windows share is mounted
    if [ ! -d "$WINDOWS_SHARE" ]; then
        echo "ERROR: Windows share not mounted at: $WINDOWS_SHARE"
        echo "Please mount your Windows share first, or update WINDOWS_SHARE path in this script"
        exit 1
    fi

    # Create directory if it doesn't exist
    mkdir -p "$WINDOWS_SHARE"

    # Clean up any existing Windows binaries from Windows share for fresh compilation
    echo "Cleaning any existing Windows binaries from Windows share..."
    binDir="$WINDOWS_SHARE/bin"
    if [ -d "$binDir" ]; then
        echo "Removing all files from Windows bin directory..."
        rm -f "$binDir"/* 2>/dev/null || true
    fi
    
    # Sync source files to Windows share (excluding bin directory entirely)
    echo "Copying source files to Windows share..."
    rsync -av \
      --exclude='bin/' \
      --exclude='.git/' \
      --exclude='.DS_Store' \
      --exclude='test/' \
      . "$WINDOWS_SHARE/"

    echo -e "${GREEN}✓ Files synced to: $WINDOWS_SHARE${NC}"
    echo ""

    echo -e "${BLUE}=== Next Steps ===${NC}"
    echo "Files have been synced to Windows. Now you need to compile them:"
    echo ""
    echo "1. Go to your Windows machine"
    echo "2. Open PowerShell"
    echo "3. Navigate to: C:\\Allan\\Source\\go\\BusinessAppCrash"
    echo ""
    echo "For C-based crashes (recommended for Windows Event Logs):"
    echo "  .\\compile-windows.ps1"
    echo "  or: compile_c_simple.bat"
    echo ""
    echo "4. After compiling, come back to Mac and run:"
    echo "   ./sync2windows.sh sync-back"
    echo "   to retrieve the compiled binaries"
else
    echo -e "${BLUE}=== Syncing back compiled binaries from Windows ===${NC}"
fi

if [ "$SYNC_BACK_ONLY" = true ]; then
    # Sync-back mode: only sync binaries, don't touch source files
    echo -e "${BLUE}=== Syncing back compiled binaries from Windows ===${NC}"
    
    echo "Checking what's in Windows share bin directory..."
    ls -la "$WINDOWS_SHARE/bin/" 2>/dev/null || echo "No bin directory found in Windows share"
    
    # Ensure local bin directory exists
    mkdir -p "./bin"
    
    # Sync only the bin directory from Windows
    echo "Syncing Windows binaries..."
    rsync -av --update --exclude="*.h" --exclude="*.res" "$WINDOWS_SHARE/bin/" "./bin/" 2>/dev/null || echo "No bin directory to sync"
    
    # Clean up any non-Windows binaries that might have been synced
    # rm -f ./bin/*-linux-* ./bin/*-macos-* ./bin/*.dylib ./bin/*.so 2>/dev/null || true
    
    echo "Checking what was synced back to local bin directory..."
    ls -la "./bin/" 2>/dev/null || echo "No local bin directory found"
    
    # Fallback: explicitly copy Windows binaries if rsync didn't work
    echo "Attempting fallback copy of Windows binaries..."
    if [ -f "$WINDOWS_SHARE/bin/${APP_NAME}.exe" ]; then
        echo "Copying ${APP_NAME}.exe..."
        cp "$WINDOWS_SHARE/bin/${APP_NAME}.exe" "./bin/" 2>/dev/null || echo "Failed to copy ${APP_NAME}.exe"
    fi
    
    if [ -f "$WINDOWS_SHARE/bin/${DLL_NAME}.dll" ]; then
        echo "Copying ${DLL_NAME}.dll..."
        cp "$WINDOWS_SHARE/bin/${DLL_NAME}.dll" "./bin/" 2>/dev/null || echo "Failed to copy ${DLL_NAME}.dll"
    fi
    
    echo "Final check of local bin directory..."
    ls -la "./bin/" 2>/dev/null || echo "No local bin directory found"
    
    echo -e "${GREEN}✓ Binaries synced back from Windows${NC}"
else
    # Normal mode: sync source files and binaries
    echo -e "${BLUE}=== Syncing changes back from Windows ===${NC}"
    
    # Sync back source files (excluding bin directory to preserve local binaries)
    echo "Syncing back source files..."
    rsync -av --update \
      --exclude='bin/' \
      --exclude='test/' \
      --exclude='.git/' \
      --exclude='.DS_Store' \
      "$WINDOWS_SHARE/" .

    echo "Syncing back Windows binaries only..."
    echo "Checking what's in Windows share bin directory..."
    ls -la "$WINDOWS_SHARE/bin/" 2>/dev/null || echo "No bin directory found in Windows share"

    # Ensure local bin directory exists
    mkdir -p "./bin"

    # Only sync Windows binaries (.exe and .dll files)
    if [ -f "$WINDOWS_SHARE/bin/${APP_NAME}.exe" ]; then
        echo "Copying ${APP_NAME}.exe..."
        cp "$WINDOWS_SHARE/bin/${APP_NAME}.exe" "./bin/" 2>/dev/null || echo "Failed to copy ${APP_NAME}.exe"
    fi
    
    if [ -f "$WINDOWS_SHARE/bin/${DLL_NAME}.dll" ]; then
        echo "Copying ${DLL_NAME}.dll..."
        cp "$WINDOWS_SHARE/bin/${DLL_NAME}.dll" "./bin/" 2>/dev/null || echo "Failed to copy ${DLL_NAME}.dll"
    fi
    
    # Check for any other Windows binaries that might have been created
    for file in "$WINDOWS_SHARE/bin/"*.exe "$WINDOWS_SHARE/bin/"*.dll; do
        if [ -f "$file" ]; then
            filename=$(basename "$file")
            echo "Copying $filename..."
            cp "$file" "./bin/" 2>/dev/null || echo "Failed to copy $filename"
        fi
    done
    
    echo "Final check of local bin directory..."
    ls -la "./bin/" 2>/dev/null || echo "No local bin directory found"
    
    echo -e "${GREEN}✓ Files synced back from Windows${NC}"
fi
echo ""

# Check for compiled binaries and show info
echo -e "${BLUE}=== Checking for compiled binaries ===${NC}"

# Extract app names from configuration
APP_NAME=$(grep "APP_NAME" app_config.h | cut -d'"' -f2)
DLL_NAME=$(grep "DLL_NAME" app_config.h | cut -d'"' -f2)

# Check for C crash test executable
if [ -f "./bin/${APP_NAME}.exe" ]; then
    echo -e "${GREEN}✓ C BusinessApp executable found: ./bin/${APP_NAME}.exe${NC}"
    ls -lh ./bin/${APP_NAME}.exe
    echo ""
    echo "C-based crash testing (recommended for Windows Event Logs):"
    echo "  .\\bin\\${APP_NAME}.exe main access_violation"
    echo "  .\\bin\\${APP_NAME}.exe main true_crash"
    echo "  .\\bin\\${APP_NAME}.exe main stack_overflow"
    echo "  .\\bin\\${APP_NAME}.exe main divide_by_zero"
    echo ""
    echo "C-based DLL crash testing:"
    echo "  .\\bin\\${APP_NAME}.exe dll access_violation"
    echo "  .\\bin\\${APP_NAME}.exe dll true_crash"
    echo "  .\\bin\\${APP_NAME}.exe dll normal"
    echo ""
    echo "Or run the full C test suite:"
    echo "  .\\test_win.ps1"
else
    echo -e "${YELLOW}⚠ C BusinessApp executable not found${NC}"
    echo "This means C compilation failed or wasn't completed on Windows."
    echo ""
    echo "To fix this:"
    echo "1. Go to Windows machine"
    echo "2. Open PowerShell"
    echo "3. cd to C:\\Allan\\Source\\go\\BusinessAppCrash"
    echo "4. Run: .\\compile-windows.ps1"
    echo "5. Run this sync script again"
fi

# Check for C DLL
if [ -f "./bin/${DLL_NAME}.dll" ]; then
    echo -e "${GREEN}✓ C BusinessAppDll found: ./bin/${DLL_NAME}.dll${NC}"
    ls -lh ./bin/${DLL_NAME}.dll
fi

echo ""

# Check for C DLL
if [ -f "./bin/${DLL_NAME}.dll" ]; then
    echo -e "${GREEN}✓ C BusinessAppDll found: ./bin/${DLL_NAME}.dll${NC}"
    ls -lh ./bin/${DLL_NAME}.dll
fi

echo ""

echo ""
echo -e "${GREEN}=== Sync Complete ===${NC}"
echo ""
echo "Files are at: $WINDOWS_SHARE"
echo ""
echo "Next steps:"
echo "1. Test C crashes: .\\test_win.ps1"
echo "2. Check Event Logs: .\\check_crashes.ps1"

