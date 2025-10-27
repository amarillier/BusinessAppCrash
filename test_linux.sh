#!/bin/bash

echo "Testing BusinessApp crash scenarios on Linux..."
echo "=============================================="

echo ""
echo "0. Version information:"
./bin/BankingApp-linux -v

echo ""
echo "0b. DLL Version information:"
./bin/BankingApp-linux dll version

echo ""
echo "0c. Shared Library Version information:"
./bin/lib_version ./bin/BankingCore.so -v

echo ""
echo "1. Normal execution:"
./bin/BankingApp-linux normal

echo ""
echo "2. Panic crash:"
./bin/BankingApp-linux panic

echo ""
echo "3. Segmentation fault:"
./bin/BankingApp-linux segfault

echo ""
echo "4. Access violation (should generate core dump):"
./bin/BankingApp-linux access_violation

echo ""
echo "5. Stack overflow:"
./bin/BankingApp-linux stack_overflow

echo ""
echo "6. Divide by zero:"
./bin/BankingApp-linux divide_by_zero

echo ""
echo "7. SO normal function (simulated):"
./bin/BankingApp-linux dll_normal

echo ""
echo "8. SO panic crash (simulated):"
./bin/BankingApp-linux dll_crash

echo ""
echo "9. SO access violation (simulated):"
./bin/BankingApp-linux dll_access_violation

echo ""
echo "Test completed. Check for crash evidence:"
echo "1. Check system logs: journalctl -f | grep BusinessApp"
echo "2. Check for core dumps: ls -la core*"
echo "3. Check dmesg: dmesg | tail -20"
echo "4. Check syslog: tail -f /var/log/syslog | grep BusinessApp"
echo "5. Check if core dumps are enabled: ulimit -c"

# "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942
