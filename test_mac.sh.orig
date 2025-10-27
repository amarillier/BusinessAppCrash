#!/bin/bash

echo "Testing BusinessApp crash scenarios on macOS..."
echo "=============================================="

echo ""
echo "0. Version information:"
./bin/BankingApp-mac -v

echo ""
echo "0b. DLL Version information:"
./bin/BankingApp-mac dll version

echo ""
echo "0c. Shared Library Version information:"
./bin/lib_version ./bin/BankingCore-arm64.dylib -v

echo ""
echo "1. Normal execution:"
./bin/BankingApp-mac normal

echo ""
echo "2. Panic crash:"
./bin/BankingApp-mac panic

echo ""
echo "3. Segmentation fault:"
./bin/BankingApp-mac segfault

echo ""
echo "4. Access violation (should generate crash report):"
./bin/BankingApp-mac access_violation

echo ""
echo "5. Stack overflow:"
./bin/BankingApp-mac stack_overflow

echo ""
echo "6. Divide by zero:"
./bin/BankingApp-mac divide_by_zero

echo ""
echo "7. DYLIB normal function (simulated):"
./bin/BankingApp-mac dll_normal

echo ""
echo "8. DYLIB panic crash (simulated):"
./bin/BankingApp-mac dll_crash

echo ""
echo "9. DYLIB access violation (simulated):"
./bin/BankingApp-mac dll_access_violation

echo ""
echo "Test completed. Check for crash reports:"
echo "1. Open Console.app and look for crash reports"
echo "2. Check ~/Library/Logs/DiagnosticReports/ for .crash files"
echo "3. Run: log show --predicate 'process == \"BusinessApp\"' --last 1h"
echo "4. Run: ls -la ~/Library/Logs/DiagnosticReports/ | grep BusinessApp"

# "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942
