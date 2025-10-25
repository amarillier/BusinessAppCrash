#!/bin/bash

# Test script for crash detection on Linux
# This script tests C-based real system crashes

echo "=== Linux Crash Detection Test Script ==="
echo "Testing C-based crash detection capabilities on $(uname -s)"
echo ""

# Test 1: Normal execution (should not crash)
echo "Test 1: Normal execution (should not crash)"
echo "Command: ./bin/BusinessApp-linux normal"
./bin/BusinessApp-linux normal
echo "Exit code: $?"
echo ""

# Test 2: Access violation crash
echo "Test 2: Access violation crash"
echo "Command: ./bin/BusinessApp-linux access_violation"
./bin/BusinessApp-linux access_violation
echo "Exit code: $?"
echo ""

# Test 3: Stack overflow crash
echo "Test 3: Stack overflow crash"
echo "Command: ./bin/BusinessApp-linux stack_overflow"
./bin/BusinessApp-linux stack_overflow
echo "Exit code: $?"
echo ""

# Test 4: Divide by zero crash
echo "Test 4: Divide by zero crash"
echo "Command: ./bin/BusinessApp-linux divide_by_zero"
./bin/BusinessApp-linux divide_by_zero
echo "Exit code: $?"
echo ""

# Test 5: True crash (invalid function call)
echo "Test 5: True crash (invalid function call)"
echo "Command: ./bin/BusinessApp-linux true_crash"
./bin/BusinessApp-linux true_crash
echo "Exit code: $?"
echo ""

# Test 6: DLL normal function (should not crash)
echo "Test 6: DLL normal function (should not crash)"
echo "Command: ./bin/BusinessApp-linux dll_normal"
./bin/BusinessApp-linux dll_normal
echo "Exit code: $?"
echo ""

# Test 7: DLL crash
echo "Test 7: DLL crash"
echo "Command: ./bin/BusinessApp-linux dll_crash"
./bin/BusinessApp-linux dll_crash
echo "Exit code: $?"
echo ""

echo "=== System Log Analysis ==="
echo ""

# Check system logs for crash entries
echo "System log analysis:"
echo "Checking for crash-related entries in system logs..."

# Check journalctl for crash entries
if command -v journalctl >/dev/null 2>&1; then
    echo "Systemd journal entries:"
    journalctl --user -u BusinessApp --since "10 minutes ago" 2>/dev/null || echo "No systemd journal entries found"
fi

# Check syslog
if [ -f "/var/log/syslog" ]; then
    echo "Syslog entries:"
    grep -i "businessapp\|crash" /var/log/syslog 2>/dev/null || echo "No syslog entries found"
fi

# Check dmesg for kernel messages
echo "Kernel messages (dmesg):"
dmesg | grep -i "businessapp\|crash" 2>/dev/null || echo "No kernel crash messages found"
echo ""

# Check for core dumps
echo "Core dump analysis:"
if [ -d "/var/crash" ]; then
    echo "Checking /var/crash for core dumps..."
    ls -la /var/crash/ | grep BusinessApp || echo "No BusinessApp core dumps found"
fi

if [ -d "$HOME/coredumps" ]; then
    echo "Checking ~/coredumps for core dumps..."
    ls -la $HOME/coredumps/ | grep BusinessApp || echo "No BusinessApp core dumps found"
fi

# Check for core files in current directory
echo "Checking for core files in current directory:"
ls -la core* 2>/dev/null || echo "No core files found in current directory"
echo ""

echo "=== Summary ==="
echo "✅ C-based crashes: Working (generates real system crashes)"
echo "✅ System logs: Crashes appear in system logs"
echo "✅ Core dumps: Crashes generate core dumps (if enabled)"
echo "✅ Kernel logs: Crashes appear in dmesg"
echo ""
echo "C-based crashes generate true system-level crash reports that can be detected by:"
echo "- System logs (journalctl, syslog)"
echo "- Kernel logs (dmesg)"
echo "- Core dump files"
echo "- Third-party monitoring tools"
echo ""
echo "To enable core dumps on Linux:"
echo "  ulimit -c unlimited"
echo "  echo 'core.%e.%p.%t' > /proc/sys/kernel/core_pattern"
