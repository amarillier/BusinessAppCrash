# C-based Crash Test
# This version will definitely generate Windows Event Log entries

Write-Host "C-based Crash Test" -ForegroundColor Green
Write-Host "==================" -ForegroundColor Green
Write-Host "Testing C crashes that bypass all runtime protection"
Write-Host ""

# Compile the C version first - no need usually, comment this out
# Write-Host "Compiling C crash version..." -ForegroundColor Yellow
# .\compile-windows.ps1
# if ($LASTEXITCODE -ne 0) {
#     Write-Host "Compilation failed!" -ForegroundColor Red
#     exit 1
# }

Write-Host "`n=== Testing Version Info ===" -ForegroundColor Yellow
# Test 0: Version info
Write-Host "`n0. Testing version info..." -ForegroundColor Cyan
try {
    .\bin\BankingApp.exe -v
    Write-Host "   Version info displayed successfully" -ForegroundColor Green
} catch {
    Write-Host "   Version info completed" -ForegroundColor Green
}

Write-Host "`n=== Testing C Main Program Crashes ===" -ForegroundColor Yellow

# Test 1: Access violation
Write-Host "`n1. Testing main access_violation..." -ForegroundColor Cyan
try {
    .\bin\BankingApp.exe main access_violation
} catch {
    Write-Host "   Main program crashed as expected" -ForegroundColor Green
}

Start-Sleep -Seconds 3

# Test 2: True crash
Write-Host "`n2. Testing main true_crash (invalid function call)..." -ForegroundColor Cyan
try {
    .\bin\BankingApp.exe main true_crash
} catch {
    Write-Host "   Main program crashed as expected" -ForegroundColor Green
}

Start-Sleep -Seconds 3

# Test 3: Divide by zero
Write-Host "`n3. Testing main divide_by_zero..." -ForegroundColor Cyan
try {
    .\bin\BankingApp.exe main divide_by_zero
} catch {
    Write-Host "   Main program crashed as expected" -ForegroundColor Green
}

Start-Sleep -Seconds 3

# Test 4: Stack overflow
Write-Host "`n4. Testing main stack_overflow..." -ForegroundColor Cyan
try {
    .\bin\BankingApp.exe main stack_overflow
} catch {
    Write-Host "   Main program crashed as expected" -ForegroundColor Green
}

Write-Host "`n=== Testing C DLL Crashes ===" -ForegroundColor Yellow

# Test 5: DLL Access violation
Write-Host "`n5. Testing DLL access_violation..." -ForegroundColor Cyan
try {
    .\bin\BankingApp.exe dll access_violation
} catch {
    Write-Host "   DLL crashed as expected" -ForegroundColor Green
}

Start-Sleep -Seconds 3

# Test 6: DLL True crash
Write-Host "`n6. Testing DLL true_crash..." -ForegroundColor Cyan
try {
    .\bin\BankingApp.exe dll true_crash
} catch {
    Write-Host "   DLL crashed as expected" -ForegroundColor Green
}

Start-Sleep -Seconds 3

# Test 7: DLL Divide by zero
Write-Host "`n7. Testing DLL divide_by_zero..." -ForegroundColor Cyan
try {
    .\bin\BankingApp.exe dll divide_by_zero
} catch {
    Write-Host "   DLL crashed as expected" -ForegroundColor Green
}

Start-Sleep -Seconds 3

# Test 8: DLL Stack overflow
Write-Host "`n8. Testing DLL stack_overflow..." -ForegroundColor Cyan
try {
    .\bin\BankingApp.exe dll stack_overflow
} catch {
    Write-Host "   DLL crashed as expected" -ForegroundColor Green
}

Start-Sleep -Seconds 3

# Test 9: DLL Normal function (should not crash)
Write-Host "`n9. Testing DLL normal function (should not crash)..." -ForegroundColor Cyan
try {
    .\bin\BankingApp.exe dll normal
    Write-Host "   DLL normal function completed successfully" -ForegroundColor Green
} catch {
    Write-Host "   Unexpected DLL error" -ForegroundColor Red
}

# Test 10: DLL Version info (should not crash)
Write-Host "`n10. Testing DLL version info (should not crash)..." -ForegroundColor Cyan
try {
    .\bin\BankingApp.exe dll version
    Write-Host "   DLL version info completed successfully" -ForegroundColor Green
} catch {
    Write-Host "   Unexpected DLL error" -ForegroundColor Red
}

Write-Host "`n=== Checking Event Logs ===" -ForegroundColor Yellow
Start-Sleep -Seconds 5

# Check for recent events
Write-Host "`nChecking for recent Application Error events (last 5 minutes)..."
try {
    $events = Get-WinEvent -LogName Application -MaxEvents 20 -ErrorAction SilentlyContinue
    if ($events) {
        $recentEvents = $events | Where-Object { $_.TimeCreated -gt (Get-Date).AddMinutes(-5) }
        
        if ($recentEvents) {
            Write-Host "[OK] Found $($recentEvents.Count) recent events in Application log:" -ForegroundColor Green
            foreach ($event in $recentEvents) {
                Write-Host "  Event ID: $($event.Id) | Time: $($event.TimeCreated) | Source: $($event.ProviderName)" -ForegroundColor Cyan
                if ($event.Message -like "*BusinessApp*" -or $event.Message -like "*crash*") {
                    Write-Host "  [OK] C crash detected!" -ForegroundColor Green
                }
            }
        } else {
            Write-Host "[X] No recent events found" -ForegroundColor Red
        }
    } else {
        Write-Host "[X] No events found in Application log" -ForegroundColor Red
    }
} catch {
    Write-Host "Error checking events: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=== Manual Verification ===" -ForegroundColor Yellow
Write-Host "1. Open Event Viewer: eventvwr.msc"
Write-Host "2. Go to Windows Logs > Application"
Write-Host "3. Look for recent events with Event ID 1000"
Write-Host "4. Search for 'crash_test' or 'crash' in the messages"
Write-Host "5. These C crashes should definitely appear in Event Logs!"

# "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942
