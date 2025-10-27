# BusinessAppCrash - C-Based Crash Testing Tool

A comprehensive cross-platform crash testing tool that generates real system-level crashes for testing crash detection and monitoring systems.

## Features

- **Real System Crashes**: Generates true system-level crashes that appear in system logs
- **Cross-Platform**: Windows (.exe/.dll), macOS (.app/.dylib), Linux (.bin/.so)
- **Universal Binaries**: macOS binaries support both Intel and Apple Silicon architectures
- **Runtime Control**: Specify how long the application runs before crashing
- **Multiple Crash Types**: Access violation, stack overflow, divide by zero, invalid function calls
- **Shared Libraries**: Native shared library support for each platform
- **Event Log Detection**: Designed to generate detectable crashes in system logs
- **Architecture Support**: AMD64 and ARM64 (when running on appropriate hardware)

## Quick Start

### Build All Platforms
```bash
make all
```

### Individual Platform Builds
```bash
# macOS
make darwin

# Linux (requires Ubuntu 18.04 setup)
make linux

# Windows (requires Windows machine)
make windows
```

### Manual Compilation
```bash
# Compile for macOS (creates universal binary for Intel and Apple Silicon)
./compile-mac.sh

# Compile for Linux only (on Linux system)
./compile-linux.sh
```

## Usage

### Basic Usage
```bash
# Windows
.\bin\BusinessApp.exe [crash_type]

# macOS
./bin/BusinessApp-mac [crash_type]

# Linux
./bin/BusinessApp-linux [crash_type]
```

### Runtime Control
```bash
# Run for 5 minutes before crashing
./bin/BusinessApp-mac -runtime 5 access_violation

# Run for 10 minutes before DLL crash
./bin/BusinessApp-linux -runtime 10 dll_crash

# Immediate crash (default)
./bin/BusinessApp.exe access_violation
```

## Crash Types

### C Executables (Real System Crashes)

| Crash Type | Description | Windows Event Log | macOS Crash Report | Linux Core Dump |
|------------|-------------|-------------------|-------------------|-----------------|
| `normal` | Normal execution | ❌ | ❌ | ❌ |
| `access_violation` | Invalid memory access | ✅ Always | ✅ Always | ✅ Always |
| `stack_overflow` | Recursive function call | ✅ Always | ✅ Always | ✅ Always |
| `divide_by_zero` | Division by zero | ✅ Always | ✅ Always | ✅ Always |
| `invalid_function` | Invalid function pointer call | ✅ Always | ✅ Always | ✅ Always |
| `dll_normal` | Normal DLL function | ❌ | ❌ | ❌ |
| `dll_crash` | DLL function that crashes | ✅ Always | ✅ Always | ✅ Always |
| `dll_access_violation` | DLL access violation | ✅ Always | ✅ Always | ✅ Always |
| `dll_stack_overflow` | DLL stack overflow | ✅ Always | ✅ Always | ✅ Always |
| `dll_divide_by_zero` | DLL divide by zero | ✅ Always | ✅ Always | ✅ Always |
| `dll_invalid_function` | DLL invalid function call | ✅ Always | ✅ Always | ✅ Always |

## C-Based Crash Executables

For reliable system-level crash detection, we provide C-based executables that generate true system crashes.

### Key Advantages

✅ **Guaranteed System Logs**: Always generates entries in Windows Event Logs, macOS crash reports, and Linux kernel logs  
✅ **Real Core Dumps**: Creates actual core dump files on Linux when enabled  
✅ **True Segmentation Faults**: Generates SIGSEGV signals that are logged by the OS  
✅ **Consistent Behavior**: Same crash behavior across all platforms  
✅ **Production Testing**: Safe for testing crash detection systems in production  
✅ **Runtime Control**: Specify how long to run before crashing

### C Crash Executables

| Platform | Executable | Shared Library | Description |
|----------|------------|----------------|-------------|
| Windows | `BusinessApp.exe` | `BusinessAppDll.dll` | C-based crashes with Windows Event Log integration |
| macOS | `BusinessApp-mac` | `BusinessAppDll.dylib` | C-based crashes with macOS crash report generation |
| Linux | `BusinessApp-linux` | `BusinessAppDll.so` | C-based crashes with Linux kernel log entries |

### Usage Examples

```bash
# macOS - Real system crash
./bin/BusinessApp-mac access_violation
# Exit code: 139 (SIGSEGV)

# Linux - Real system crash  
./bin/BusinessApp-linux access_violation
# Exit code: 139 (SIGSEGV)

# Windows - Real system crash with Event Log entry
.\bin\BusinessApp.exe access_violation
# Exit code: 139 (SIGSEGV) + Event Log entry

# Runtime control - run for 5 minutes before crashing
./bin/BusinessApp-mac -runtime 5 access_violation
# Runs for 5 minutes, then crashes
```

## Crash Detection

### Windows

**Event Logs:**
- Event ID: 1000 (Application Error)
- Source: BusinessApp.exe
- Description: Includes crash details and memory addresses

**Testing:**
```bash
# Run crash test
.\bin\BusinessApp.exe access_violation

# Check Event Logs
eventvwr.msc
# Navigate to: Windows Logs > Application
# Look for: Event ID 1000, Source: BusinessApp.exe
```

### macOS

**Crash Reports:**
- Location: `~/Library/Logs/DiagnosticReports/`
- Console.app: Look for BusinessApp-mac entries
- System logs: `log show --predicate 'process == "BusinessApp-mac"'`

**Testing:**
```bash
# Run crash test
./bin/BusinessApp-mac access_violation

# Check crash reports
ls ~/Library/Logs/DiagnosticReports/ | grep BusinessApp

# Check Console.app
open -a Console
# Look for BusinessApp-mac entries
```

### Linux

**Core Dumps and Logs:**
- Core dumps: `/var/crash/` or `~/coredumps/`
- System logs: `journalctl`, `dmesg`, `/var/log/syslog`
- Kernel logs: `dmesg | grep BusinessApp`

**Testing:**
```bash
# Enable core dumps
ulimit -c unlimited

# Run crash test
./bin/BusinessApp-linux access_violation

# Check for core dumps
ls /var/crash/ | grep BusinessApp
ls ~/coredumps/ | grep BusinessApp

# Check system logs
journalctl --since "5 minutes ago" | grep BusinessApp
dmesg | grep BusinessApp
```

## Configuration

### Application Configuration

Use `configure_app.sh` to customize application names, versions, and publishers:

```bash
# Use defaults (BusinessApp)
./configure_app.sh

# Custom application
./configure_app.sh "MyApp" "MyCompany" "2" "1"

# Custom application and DLL
./configure_app.sh "MyApp" "MyCompany" "2" "1" "MyDll" "MyCompany" "1" "5"
```

### What Gets Updated

The configure_app.sh script updates the following files:
- `app_config.h` - C configuration header
- `compile-mac.sh` - macOS compilation script
- `compile-linux.sh` - Linux compilation script
- `Makefile` - Build automation
- `sync2ubuntu18.sh` - Linux sync script
- `test_mac.sh` - macOS test script
- `test_linux.sh` - Linux test script
- `test_win.ps1` - Windows test script
- `compile-windows.ps1` - Windows compilation script
- `version_info.rc` - Windows resource file
- `version_info_dll.rc` - Windows DLL resource file

### Post-Configuration Steps

After running `configure_app.sh`, rebuild the application:

```bash
# Clean and rebuild
make clean
make all

# Or rebuild specific platforms
make darwin
make linux
make windows
```

## File Structure

```
BusinessAppCrash/
├── crash_main.c           # C crash executable source
├── crash_dll.c            # C shared library source
├── app_config.h           # C configuration header
├── Makefile               # Build system
├── compile-mac.sh         # macOS C compilation script
├── compile-linux.sh       # Linux C compilation script
├── compile-windows.ps1    # Windows C compilation script
├── sync2ubuntu18.sh       # Ubuntu 18.04 sync script
├── sync2windows.sh        # Windows sync script
├── configure_app.sh       # Application configuration script
├── test_win.ps1           # Windows testing script
├── test_mac.sh            # macOS testing script
├── test_linux.sh          # Linux testing script
├── bin/                   # Compiled binaries
│   ├── BusinessApp.exe    # Windows C executable
│   ├── BusinessApp.dll    # Windows C shared library
│   ├── BusinessApp-mac    # macOS C executable
│   ├── BusinessAppDll.dylib # macOS shared library
│   ├── BusinessApp-linux  # Linux C executable
│   └── BusinessAppDll.so  # Linux shared library
├── BusinessApp.h          # C header file
└── BusinessApp-arm64.h    # ARM64 C header file
```

## Prerequisites

### Windows
- GCC (MinGW-w64) or Visual Studio
- Windows SDK

### macOS
- Xcode Command Line Tools
- GCC
- **Universal Binary Support**: Automatically creates binaries that work on both Intel and Apple Silicon Macs

### Linux
- GCC and build tools

**Ubuntu 18.04 Setup:**
```bash
sudo apt update && sudo apt install -y gcc pkg-config build-essential
```

## Architecture Support

- **AMD64**: All platforms
- **ARM64**: Only when running on actual ARM64 hardware (Apple Silicon, ARM64 Linux)

## Build System

### Makefile Targets

| Target | Description |
|--------|-------------|
| `all` | Build all platforms |
| `darwin` | Build macOS |
| `linux` | Build Linux (syncs to Ubuntu 18.04) |
| `windows` | Sync to Windows for compilation |
| `windows-sync-back` | Retrieve compiled Windows binaries |
| `clean` | Clean build artifacts |
| `help` | Show help message |

### Recommended Workflow

```bash
# Build everything
make all

# For Windows builds
make windows
# Go to Windows, run: .\compile-windows.ps1
make windows-sync-back

# Clean up
make clean
```

## Testing

### Test Scripts

- **Windows**: `test_win.ps1` - Tests C-based crashes
- **macOS**: `test_mac.sh` - Tests C-based crashes
- **Linux**: `test_linux.sh` - Tests C-based crashes

### Running Tests

```bash
# Windows
.\test_win.ps1

# macOS
./test_mac.sh

# Linux
./test_linux.sh
```

## Troubleshooting

### Common Issues

**Windows:**
- Ensure Windows Defender isn't blocking the application
- Check Event Viewer manually: `eventvwr.msc` → Windows Logs → Application
- Verify GCC/MinGW is installed and in PATH

**macOS:**
- Check Console.app for crash reports
- Verify Xcode Command Line Tools are installed
- Check system logs: `log show --predicate 'process == "BusinessApp-mac"'`

**Linux:**
- Enable core dumps: `ulimit -c unlimited`
- Check system logs: `journalctl --since "5 minutes ago"`
- Verify GCC is installed: `gcc --version`

### Runtime Parameter Issues

If the `-runtime` parameter isn't working:
- Ensure you're using the correct syntax: `-runtime <minutes> <crash_type>`
- Check that the minutes value is a positive integer
- Verify the crash type is valid

## Examples

### Basic Crash Testing
```bash
# Immediate crashes
./bin/BusinessApp-mac access_violation
./bin/BusinessApp-linux stack_overflow
.\bin\BusinessApp.exe divide_by_zero
```

### Runtime Testing
```bash
# Run for 2 minutes before crashing
./bin/BusinessApp-mac -runtime 2 access_violation

# Run for 30 minutes before DLL crash
./bin/BusinessApp-linux -runtime 30 dll_crash

# Run for 1 hour before stack overflow
.\bin\BusinessApp.exe -runtime 60 stack_overflow
```

### Version Information
```bash
# Show application version
./bin/BusinessApp-mac -v

# Show DLL version
./bin/BusinessApp-mac dll_version
```

## License

This project is provided as-is for crash testing and monitoring system validation purposes.

## "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942