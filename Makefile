# BusinessAppCrash Makefile
# Cross-platform build system for C crash simulation tool

.PHONY: all darwin linux windows windows-sync-back clean test help

# Default target (C code for all platforms)
all: darwin linux windows

# Darwin (macOS) builds
darwin:
	@echo "Building for macOS..."
	@./compile-mac.sh
	@echo "✓ macOS build complete!"

# Windows builds (syncs to Windows for compilation)
windows:
	@echo "Syncing to Windows for compilation..."
	@chmod +x sync2windows.sh
	@./sync2windows.sh
	@echo "✓ Windows sync complete!"
	@echo ""
	@echo "Next steps:"
	@echo "1. Go to Windows machine"
	@echo "2. Run: compile-windows.ps1"
	@echo "3. Run: make windows-sync-back"

# Windows sync back (retrieves compiled binaries)
windows-sync-back:
	@echo "Syncing back compiled Windows binaries..."
	@chmod +x sync2windows.sh
	@./sync2windows.sh sync-back
	@echo "✓ Windows binaries synced back!"

# Linux builds (syncs to Ubuntu 18.04 and compiles)
linux:
	@echo "Building for Linux (syncing to Ubuntu 18.04)..."
	@chmod +x sync2ubuntu18.sh
	@./sync2ubuntu18.sh
	@echo "✓ Linux build complete!"

# Linux builds (local only - requires Linux system)
linux-local:
	@echo "Building for Linux (local)..."
	@chmod +x compile-linux.sh
	@./compile-linux.sh
	@echo "✓ Local Linux build complete!"

# Test all platforms
test: test-darwin test-windows test-linux

# Test macOS
test-darwin:
	@echo "Testing macOS builds..."
	@chmod +x test_mac.sh
	@./test_mac.sh

# Test Windows
test-windows:
	@echo "Testing Windows builds..."
	@chmod +x test_win.ps1
	@powershell -ExecutionPolicy Bypass -File test_win.ps1

# Test Linux
test-linux:
	@echo "Testing Linux builds..."
	@chmod +x test_linux.sh
	@./test_linux.sh

# Clean build artifacts
clean:
	@echo "Cleaning build artifacts..."
	@rm -rf bin/
	@rm -f *.exe *.dll *.dylib *.so
	@rm -f *.h
	@rm -f lib_version
	@echo "Cleaning variant resource files (keeping BusinessApp* only)..."
	@find ./ -name "*.res" ! -name "BusinessApp*.res" -delete
	@find ./Inno -name "*.iss" ! -name "BusinessApp.iss" -delete
	@./configure_app.sh "BusinessApp" "Tanium" "2" "1" "BusinessAppDll" "Tanium" "1" "5"
	@echo "✓ Clean complete!"

# Clean only binaries (keep source files)
clean-bin:
	@echo "Cleaning binaries only..."
	@rm -rf bin/
	@rm -f BankingApp-linux*
	@rm -f *.dll
	@rm -f *.dylib
	@rm -f *.so
	@echo "✓ Binary clean complete!"

# Show help
help:
	@echo "BusinessAppCrash Build System"
	@echo "============================"
	@echo ""
	@echo "Available targets:"
	@echo "  all                - Build for all platforms (C code only)"
	@echo "  darwin             - Build for macOS (C code)"
	@echo "  windows            - Sync to Windows for C compilation"
	@echo "  windows-sync-back  - Sync back compiled Windows binaries"
	@echo "  linux              - Build for Linux (syncs to Ubuntu 18.04)"
	@echo "  linux-local        - Build for Linux locally (requires Linux system)"
	@echo "  test               - Test all platforms"
	@echo "  test-darwin        - Test macOS builds"
	@echo "  test-windows       - Test Windows builds"
	@echo "  test-linux         - Test Linux builds"
	@echo "  clean              - Clean all build artifacts"
	@echo "  clean-bin          - Clean only binaries (keep source files)"
	@echo "  help               - Show this help message"
	@echo ""
	@echo "Recommended Workflow:"
	@echo "  make all           # C for all platforms"
	@echo "  make windows       # Sync to Windows"
	@echo "  # Go to Windows, run: .\\compile-windows.ps1"
	@echo "  make windows-sync-back  # Sync back binaries"
	@echo ""
	@echo "Examples:"
	@echo "  make all           # Build everything"
	@echo "  make darwin        # Build only macOS"
	@echo "  make linux         # Build Linux via Ubuntu sync"
	@echo "  make test-darwin   # Test macOS builds"
	@echo "  make clean         # Clean everything"

# Check prerequisites
check-deps:
	@echo "Checking dependencies..."
	@command -v gcc >/dev/null 2>&1 || { echo "❌ gcc is not installed"; exit 1; }
	@echo "✓ gcc is installed"
	@command -v rsync >/dev/null 2>&1 || { echo "❌ rsync is not installed"; exit 1; }
	@echo "✓ rsync is installed"
	@command -v ssh >/dev/null 2>&1 || { echo "❌ ssh is not installed"; exit 1; }
	@echo "✓ ssh is installed"
	@echo "✓ All dependencies are available"

# Setup Ubuntu 18.04 target (run this once to configure)
setup-ubuntu:
	@echo "Setting up Ubuntu 18.04 target..."
	@echo "Please update the following variables in sync2ubuntu18.sh:"
	@echo "  - UBUNTU_USER: Your Ubuntu username"
	@echo "  - UBUNTU_HOST: Your Ubuntu IP address"
	@echo "  - UBUNTU_PATH: Path to BusinessAppCrash on Ubuntu"
	@echo ""
	@echo "Then run: make linux"

# Show build status
status:
	@echo "Build Status"
	@echo "============"
	@echo "Binaries in bin/:"
	@ls -la bin/ 2>/dev/null || echo "No bin/ directory found"
	@echo ""
	@echo "Header files:"
	@ls -la *.h 2>/dev/null || echo "No header files found"
	@echo ""
	@echo "Architecture: $(shell uname -m)"
	@echo "OS: $(shell uname -s)"

# Install dependencies (macOS)
install-deps-mac:
	@echo "Installing dependencies for macOS..."
	@command -v brew >/dev/null 2>&1 || { echo "❌ Homebrew not found. Install from https://brew.sh"; exit 1; }
	@brew install gcc
	@echo "✓ Dependencies installed"

# Install dependencies (Ubuntu 18.04)
install-deps-ubuntu:
	@echo "Installing dependencies for Ubuntu 18.04..."
	@sudo apt update
	@sudo apt install -y gcc pkg-config build-essential rsync openssh-client
	@echo "✓ Dependencies installed"

# Quick test (runs one crash type on each platform)
quick-test:
	@echo "Quick test - running access_violation on each platform..."
	@echo "macOS:"
	@./bin/MechanicalBeans-mac access_violation || echo "macOS test failed"
	@echo "Windows:"
	@./bin/MechanicalBeans.exe access_violation || echo "Windows test failed"
	@echo "Linux:"
	@./bin/MechanicalBeans-linux access_violation || echo "Linux test failed"

# "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942
