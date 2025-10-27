#!/bin/bash

# Application Configuration Script
# This script helps you quickly configure different application names and versions

# Function to generate a random GUID (without outer braces)
generate_guid() {
    # Generate 8 random hex characters
    part1=$(openssl rand -hex 4 | tr '[:lower:]' '[:upper:]')
    # Generate 4 random hex characters
    part2=$(openssl rand -hex 2 | tr '[:lower:]' '[:upper:]')
    # Generate 4 random hex characters
    part3=$(openssl rand -hex 2 | tr '[:lower:]' '[:upper:]')
    # Generate 4 random hex characters
    part4=$(openssl rand -hex 2 | tr '[:lower:]' '[:upper:]')
    # Generate 12 random hex characters
    part5=$(openssl rand -hex 6 | tr '[:lower:]' '[:upper:]')
    
    echo "$part1-$part2-$part3-$part4-$part5"
}

echo "=== BusinessAppCrash Configuration ==="
echo ""

# Default values
DEFAULT_APP_NAME="BusinessApp"
DEFAULT_APP_PUBLISHER="BusinessApp Team"
DEFAULT_APP_VERSION_MAJOR="1"
DEFAULT_APP_VERSION_MINOR="0"
DEFAULT_DLL_NAME="BusinessAppDll"
DEFAULT_DLL_PUBLISHER="BusinessApp Team"
DEFAULT_DLL_VERSION_MAJOR="1"
DEFAULT_DLL_VERSION_MINOR="0"

# Read current values or use defaults
APP_NAME=${1:-$DEFAULT_APP_NAME}
APP_PUBLISHER=${2:-$DEFAULT_APP_PUBLISHER}
APP_VERSION_MAJOR=${3:-$DEFAULT_APP_VERSION_MAJOR}
APP_VERSION_MINOR=${4:-$DEFAULT_APP_VERSION_MINOR}
DLL_NAME=${5:-$DEFAULT_DLL_NAME}
DLL_PUBLISHER=${6:-$DEFAULT_DLL_PUBLISHER}
DLL_VERSION_MAJOR=${7:-$DEFAULT_DLL_VERSION_MAJOR}
DLL_VERSION_MINOR=${8:-$DEFAULT_DLL_VERSION_MINOR}

echo "Configuring application:"
echo "  App Name: $APP_NAME"
echo "  App Publisher: $APP_PUBLISHER"
echo "  App Version: $APP_VERSION_MAJOR.$APP_VERSION_MINOR"
echo "  DLL Name: $DLL_NAME"
echo "  DLL Publisher: $DLL_PUBLISHER"
echo "  DLL Version: $DLL_VERSION_MAJOR.$DLL_VERSION_MINOR"
echo ""

# Update C configuration
echo "Updating C configuration (app_config.h)..."
cat > app_config.h << EOF
// Application Configuration
// Edit these values to simulate different applications and versions

// Application Information
#define APP_NAME "$APP_NAME"
#define APP_PUBLISHER "$APP_PUBLISHER"
#define APP_VERSION_MAJOR $APP_VERSION_MAJOR
#define APP_VERSION_MINOR $APP_VERSION_MINOR
#define APP_PURPOSE "Cross-platform crash testing tool"

// DLL/Shared Library Information
#define DLL_NAME "$DLL_NAME"
#define DLL_PUBLISHER "$DLL_PUBLISHER"
#define DLL_VERSION_MAJOR $DLL_VERSION_MAJOR
#define DLL_VERSION_MINOR $DLL_VERSION_MINOR
#define DLL_PURPOSE "Cross-platform crash testing shared library"

// Build Information (automatically set)
#define BUILD_DATE __DATE__
#define BUILD_TIME __TIME__
EOF


echo "✓ Configuration updated!"

# Update build scripts with new app name
echo "Updating build scripts..."

# Create backup of original files if they don't exist
if [ ! -f "compile-mac.sh.orig" ]; then
    cp compile-mac.sh compile-mac.sh.orig 2>/dev/null || true
fi
if [ ! -f "Makefile.orig" ]; then
    cp Makefile Makefile.orig 2>/dev/null || true
fi
# if [ ! -f "sync2windows.sh.orig" ]; then
#     cp sync2windows.sh sync2windows.sh.orig 2>/dev/null || true
# fi
if [ ! -f "sync2ubuntu18.sh.orig" ]; then
    cp sync2ubuntu18.sh sync2ubuntu18.sh.orig 2>/dev/null || true
fi
if [ ! -f "test_mac.sh.orig" ]; then
    cp test_mac.sh test_mac.sh.orig 2>/dev/null || true
fi
if [ ! -f "test_linux.sh.orig" ]; then
    cp test_linux.sh test_linux.sh.orig 2>/dev/null || true
fi
if [ ! -f "test_win.ps1.orig" ]; then
    cp test_win.ps1 test_win.ps1.orig 2>/dev/null || true
fi

# Restore original files first
if [ -f "compile-mac.sh.orig" ]; then
    cp compile-mac.sh.orig compile-mac.sh
fi
# Skip Makefile update to preserve manual changes
# if [ -f "Makefile.orig" ]; then
#     cp Makefile.orig Makefile
# fi
# if [ -f "sync2windows.sh.orig" ]; then
#     cp sync2windows.sh.orig sync2windows.sh
# fi
if [ -f "sync2ubuntu18.sh.orig" ]; then
    cp sync2ubuntu18.sh.orig sync2ubuntu18.sh
fi
if [ -f "test_mac.sh.orig" ]; then
    cp test_mac.sh.orig test_mac.sh
fi
if [ -f "test_linux.sh.orig" ]; then
    cp test_linux.sh.orig test_linux.sh
fi
if [ -f "test_win.ps1.orig" ]; then
    cp test_win.ps1.orig test_win.ps1
fi

# Update compile-mac.sh
if [ -f "compile-mac.sh" ]; then
    echo "  Updating compile-mac.sh..."
    # First reset to defaults (BusinessApp/BusinessAppDll)
    cp compile-mac.sh.orig compile-mac.sh
    # Then apply new configuration from defaults
    sed -i.bak "s/Compiling [A-Za-z][A-Za-z0-9]* for MacOS platforms/Compiling $APP_NAME for MacOS platforms/g" compile-mac.sh
    sed -i.bak "s/BusinessApp-mac/$APP_NAME-mac/g" compile-mac.sh
    sed -i.bak "s/BusinessApp-linux/$APP_NAME-linux/g" compile-mac.sh
    sed -i.bak "s/BusinessApp-arm64/$APP_NAME-arm64/g" compile-mac.sh
    sed -i.bak "s/BusinessApp-arm64\.dylib/$DLL_NAME-arm64.dylib/g" compile-mac.sh
    sed -i.bak "s/BusinessApp\.dylib/$DLL_NAME.dylib/g" compile-mac.sh
    sed -i.bak "s/BusinessApp\.so/$DLL_NAME.so/g" compile-mac.sh
    sed -i.bak "s/BusinessAppDll\.dylib/$DLL_NAME.dylib/g" compile-mac.sh
    sed -i.bak "s/BusinessAppDll\.so/$DLL_NAME.so/g" compile-mac.sh
    sed -i.bak "s/BusinessAppDll-arm64\.dylib/$DLL_NAME-arm64.dylib/g" compile-mac.sh
    rm -f compile-mac.sh.bak
fi

# Update compile-linux.sh
if [ -f "compile-linux.sh" ]; then
    echo "  Updating compile-linux.sh..."
    # First reset to defaults (BusinessApp/BusinessAppDll)
    cp compile-linux.sh.orig compile-linux.sh
    # Then apply new configuration from defaults
    sed -i.bak "s/Compiling [A-Za-z][A-Za-z0-9]* for Linux/Compiling $APP_NAME for Linux/g" compile-linux.sh
    sed -i.bak "s/BusinessApp-linux/$APP_NAME-linux/g" compile-linux.sh
    sed -i.bak "s/BusinessApp-arm64/$APP_NAME-arm64/g" compile-linux.sh
    sed -i.bak "s/BusinessApp\.so/$DLL_NAME.so/g" compile-linux.sh
    sed -i.bak "s/BusinessAppDll\.so/$DLL_NAME.so/g" compile-linux.sh
    rm -f compile-linux.sh.bak
fi

# Update Makefile
if [ -f "Makefile" ]; then
    echo "  Updating Makefile..."
    sed -i.bak "s/BusinessApp-mac/$APP_NAME-mac/g" Makefile
    sed -i.bak "s/BusinessApp-linux/$APP_NAME-linux/g" Makefile
    sed -i.bak "s/BusinessApp-arm64/$APP_NAME-arm64/g" Makefile
    sed -i.bak "s/BusinessApp\.exe/$APP_NAME.exe/g" Makefile
    sed -i.bak "s/BusinessAppDll\.dll/$DLL_NAME.dll/g" Makefile
    sed -i.bak "s/BusinessApp\.dylib/$DLL_NAME.dylib/g" Makefile
    sed -i.bak "s/BusinessApp\.so/$DLL_NAME.so/g" Makefile
    rm -f Makefile.bak
fi

# Update sync2windows.sh - DISABLED to preserve user's working binDir fix
# if [ -f "sync2windows.sh" ]; then
#     echo "  Updating sync2windows.sh..."
#     sed -i.bak "s/BusinessApp\.exe/$APP_NAME.exe/g" sync2windows.sh
#     sed -i.bak "s/BusinessAppDll\.dll/$DLL_NAME.dll/g" sync2windows.sh
#     sed -i.bak "s/BusinessApp-go\.exe/$APP_NAME-go.exe/g" sync2windows.sh
#     rm -f sync2windows.sh.bak
# fi

# Update sync2ubuntu18.sh
if [ -f "sync2ubuntu18.sh" ]; then
    echo "  Updating sync2ubuntu18.sh..."
    # First reset to defaults (BusinessApp/BusinessAppDll)
    cp sync2ubuntu18.sh.orig sync2ubuntu18.sh
    # Then apply new configuration from defaults
    sed -i.bak "s/BusinessApp-linux/$APP_NAME-linux/g" sync2ubuntu18.sh
    sed -i.bak "s/BusinessApp-c-linux/$APP_NAME-c-linux/g" sync2ubuntu18.sh
    sed -i.bak "s/BusinessApp-arm64/$APP_NAME-arm64/g" sync2ubuntu18.sh
    sed -i.bak "s/BusinessApp\.so/$DLL_NAME.so/g" sync2ubuntu18.sh
    sed -i.bak "s/BusinessAppDll\.so/$DLL_NAME.so/g" sync2ubuntu18.sh
    rm -f sync2ubuntu18.sh.bak
fi

# Update test scripts
if [ -f "test_mac.sh" ]; then
    echo "  Updating test_mac.sh..."
    # First reset to defaults (BusinessApp/BusinessAppDll)
    cp test_mac.sh.orig test_mac.sh
    # Then apply new configuration from defaults
    sed -i.bak "s/BusinessApp-mac/$APP_NAME-mac/g" test_mac.sh
    sed -i.bak "s/BusinessApp-arm64\.dylib/$DLL_NAME-arm64.dylib/g" test_mac.sh
    rm -f test_mac.sh.bak
fi

if [ -f "test_linux.sh" ]; then
    echo "  Updating test_linux.sh..."
    # First reset to defaults (BusinessApp/BusinessAppDll)
    cp test_linux.sh.orig test_linux.sh
    # Then apply new configuration from defaults
    sed -i.bak "s/BusinessApp-linux/$APP_NAME-linux/g" test_linux.sh
    sed -i.bak "s/BusinessApp\.so/$DLL_NAME.so/g" test_linux.sh
    rm -f test_linux.sh.bak
fi

if [ -f "test_win.ps1" ]; then
    echo "  Updating test_win.ps1..."
    # First reset to defaults (BusinessApp/BusinessAppDll)
    cp test_win.ps1.orig test_win.ps1
    # Then apply new configuration from defaults
    sed -i.bak "s/BusinessApp\.exe/$APP_NAME.exe/g" test_win.ps1
    sed -i.bak "s/BusinessAppDll\.dll/$DLL_NAME.dll/g" test_win.ps1
    rm -f test_win.ps1.bak
fi

if [ -f "compile-windows.ps1" ]; then
    echo "  Updating compile-windows.ps1..."
    # First reset to defaults (BusinessApp/BusinessAppDll)
    cp compile-windows.ps1.orig compile-windows.ps1
    # Then apply new configuration from defaults
    sed -i.bak "s/BusinessApp\.exe/$APP_NAME.exe/g" compile-windows.ps1
    sed -i.bak "s/BusinessAppDll\.dll/$DLL_NAME.dll/g" compile-windows.ps1
    sed -i.bak "s/BusinessApp\.res/$APP_NAME.res/g" compile-windows.ps1
    sed -i.bak "s/BusinessAppDll\.res/$DLL_NAME.res/g" compile-windows.ps1
    rm -f compile-windows.ps1.bak
fi

# Update Windows resource files
if [ -f "version_info.rc" ]; then
    echo "  Updating version_info.rc..."
    # First reset to defaults (BusinessApp/BusinessAppDll)
    cp version_info.rc.orig version_info.rc
    # Then apply new configuration from defaults
    sed -i.bak "s/BusinessAppCrash Team/$APP_PUBLISHER/g" version_info.rc
    sed -i.bak "s/BusinessAppCrash - Windows Event Log Crash Testing Tool/$APP_NAME - Windows Event Log Crash Testing Tool/g" version_info.rc
    sed -i.bak "s/BusinessAppCrash/$APP_NAME/g" version_info.rc
    sed -i.bak "s/BusinessApp\.exe/$APP_NAME.exe/g" version_info.rc
    sed -i.bak "s/1\.0\.0\.0/$APP_VERSION_MAJOR.$APP_VERSION_MINOR.0.0/g" version_info.rc
    rm -f version_info.rc.bak
fi

if [ -f "version_info_dll.rc" ]; then
    echo "  Updating version_info_dll.rc..."
    # First reset to defaults (BusinessApp/BusinessAppDll)
    cp version_info_dll.rc.orig version_info_dll.rc
    # Then apply new configuration from defaults
    sed -i.bak "s/BusinessAppCrash Team/$DLL_PUBLISHER/g" version_info_dll.rc
    sed -i.bak "s/BusinessAppDll - Windows Event Log Crash Testing DLL/$DLL_NAME - Windows Event Log Crash Testing DLL/g" version_info_dll.rc
    sed -i.bak "s/BusinessAppDll/$DLL_NAME/g" version_info_dll.rc
    sed -i.bak "s/BusinessAppDll\.dll/$DLL_NAME.dll/g" version_info_dll.rc
    sed -i.bak "s/1\.0\.0\.0/$DLL_VERSION_MAJOR.$DLL_VERSION_MINOR.0.0/g" version_info_dll.rc
    rm -f version_info_dll.rc.bak
fi

# Update Inno Setup configuration
echo "Updating Inno Setup configuration..."
if [ -f "Inno/BusinessApp.iss" ]; then
    # Generate a new random GUID for the AppId
    NEW_GUID=$(generate_guid)
    echo "  Generated new AppId: $NEW_GUID"
    
    # Create new Inno Setup file with new app name
    NEW_INNO_FILE="Inno/${APP_NAME}.iss"
    cp "Inno/BusinessApp.iss" "$NEW_INNO_FILE"
    
    # Update all references in the new file
    sed -i.bak "s/BusinessApp/$APP_NAME/g" "$NEW_INNO_FILE"
    sed -i.bak "s/1\.0/$APP_VERSION_MAJOR.$APP_VERSION_MINOR/g" "$NEW_INNO_FILE"
    # Use app name as publisher instead of separate publisher parameter
    sed -i.bak "s/MyAppPublisher \"[^\"]*\"/MyAppPublisher \"$APP_NAME\"/g" "$NEW_INNO_FILE"
    sed -i.bak "s/BusinessAppDll/$DLL_NAME/g" "$NEW_INNO_FILE"
    sed -i.bak "s/BusinessApp-Setup/$APP_NAME-Setup/g" "$NEW_INNO_FILE"
    
    # Update the AppId with the new random GUID (preserve double opening brace required by Inno Setup)
    sed -i.bak "s/AppId={{[^}]*}}/AppId={{$NEW_GUID}/g" "$NEW_INNO_FILE"
    
    # Fix the DLL name in the MyDLLName define (it gets changed by the previous sed)
    sed -i.bak "s/MyDLLName \"${APP_NAME}Dll\.dll\"/MyDLLName \"${DLL_NAME}.dll\"/g" "$NEW_INNO_FILE"
    
    # Update PowerShell script to use new Inno file
    if [ -f "compile-windows.ps1" ]; then
        # Replace any existing .iss reference with the new app name
        sed -i.bak "s/Inno\\\\[^.]*\\.iss/Inno\\\\$APP_NAME.iss/g" compile-windows.ps1
        rm -f compile-windows.ps1.bak
    fi
    
    # Update PowerShell script .orig file
    if [ -f "compile-windows.ps1.orig" ]; then
        # Replace any existing .iss reference with the new app name
        sed -i.bak "s/Inno\\\\[^.]*\\.iss/Inno\\\\$APP_NAME.iss/g" compile-windows.ps1.orig
        rm -f compile-windows.ps1.orig.bak
    fi
    
    rm -f "$NEW_INNO_FILE.bak"
    echo "  Created: $NEW_INNO_FILE"
    echo "  Updated: compile-windows.ps1"
    echo "  Updated: compile-windows.ps1.orig"
fi

echo "✓ Build scripts updated!"
echo ""
echo "Usage examples:"
echo "  ./configure_app.sh                                    # Use defaults"
echo "  ./configure_app.sh \"MyApp\" \"MyCompany\" 2 1        # Custom app"
echo "  ./configure_app.sh \"MyApp\" \"MyCompany\" 2 1 \"MyDll\" \"MyCompany\" 1 5  # Custom app and DLL"
echo ""
echo "After configuration, rebuild with:"
echo "  make all"

# "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942
