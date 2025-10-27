# BusinessAppCrash Event Log Checker
# Run this script to check for crash events in Windows Event Logs

Write-Host "BusinessAppCrash Event Log Checker" -ForegroundColor Green
Write-Host "=================================" -ForegroundColor Green

# Check Application log for BusinessApp crashes
Write-Host "`n1. Checking Application log for BusinessApp crashes..." -ForegroundColor Yellow
try {
    $appEvents = Get-WinEvent -FilterHashtable @{LogName='Application'; ID=1000,1001,1002} -MaxEvents 50 -ErrorAction Stop | Where-Object {$_.Message -like "*BusinessApp*"}
    if ($appEvents) {
        Write-Host "✓ Found $($appEvents.Count) BusinessApp crash events in Application log:" -ForegroundColor Green
        $appEvents | ForEach-Object {
            Write-Host "  Event ID: $($_.Id) | Time: $($_.TimeCreated) | Source: $($_.ProviderName)" -ForegroundColor Cyan
            Write-Host "  Message: $($_.Message.Substring(0, [Math]::Min(150, $_.Message.Length)))..." -ForegroundColor Gray
            Write-Host ""
        }
    } else {
        Write-Host "✗ No BusinessApp crashes found in Application log" -ForegroundColor Red
    }
} catch {
    Write-Host "✗ Error checking Application log: $($_.Exception.Message)" -ForegroundColor Red
}

# Check System log for crashes
Write-Host "`n2. Checking System log for BusinessApp service crashes..." -ForegroundColor Yellow
try {
    $sysEvents = Get-WinEvent -FilterHashtable @{LogName='System'; ID=7034} -MaxEvents 20 -ErrorAction Stop | Where-Object {$_.Message -like "*BusinessApp*"}
    if ($sysEvents) {
        Write-Host "✓ Found $($sysEvents.Count) BusinessApp service events in System log:" -ForegroundColor Green
        $sysEvents | ForEach-Object {
            Write-Host "  Event ID: $($_.Id) | Time: $($_.TimeCreated) | Source: $($_.ProviderName)" -ForegroundColor Cyan
            Write-Host "  Message: $($_.Message.Substring(0, [Math]::Min(150, $_.Message.Length)))..." -ForegroundColor Gray
            Write-Host ""
        }
    } else {
        Write-Host "✗ No BusinessApp service events found in System log" -ForegroundColor Red
    }
} catch {
    Write-Host "✗ Error checking System log: $($_.Exception.Message)" -ForegroundColor Red
}

# Check for recent Application Error events (last 10 minutes)
Write-Host "`n3. Checking for recent Application Error events (last 10 minutes)..." -ForegroundColor Yellow
try {
    $recentEvents = Get-WinEvent -FilterHashtable @{LogName='Application'; ID=1000} -MaxEvents 20 -ErrorAction Stop | Where-Object {$_.TimeCreated -gt (Get-Date).AddMinutes(-10)}
    if ($recentEvents) {
        Write-Host "✓ Found $($recentEvents.Count) recent Application Error events:" -ForegroundColor Green
        $recentEvents | ForEach-Object {
            Write-Host "  Time: $($_.TimeCreated) | Source: $($_.ProviderName)" -ForegroundColor Cyan
            Write-Host "  Message: $($_.Message.Substring(0, [Math]::Min(150, $_.Message.Length)))..." -ForegroundColor Gray
            Write-Host ""
        }
    } else {
        Write-Host "✗ No recent Application Error events found" -ForegroundColor Red
    }
} catch {
    Write-Host "✗ Error checking recent events: $($_.Exception.Message)" -ForegroundColor Red
}

# Check for Windows Error Reporting events
Write-Host "`n4. Checking Windows Error Reporting (WER) events..." -ForegroundColor Yellow
try {
    $werEvents = Get-WinEvent -FilterHashtable @{LogName='Application'; ID=1001} -MaxEvents 20 -ErrorAction Stop | Where-Object {$_.Message -like "*BusinessApp*" -or $_.Message -like "*crash*"}
    if ($werEvents) {
        Write-Host "✓ Found $($werEvents.Count) Windows Error Reporting events:" -ForegroundColor Green
        $werEvents | ForEach-Object {
            Write-Host "  Time: $($_.TimeCreated) | Source: $($_.ProviderName)" -ForegroundColor Cyan
            Write-Host "  Message: $($_.Message.Substring(0, [Math]::Min(150, $_.Message.Length)))..." -ForegroundColor Gray
            Write-Host ""
        }
    } else {
        Write-Host "✗ No Windows Error Reporting events found" -ForegroundColor Red
    }
} catch {
    Write-Host "✗ Error checking WER events: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=== Summary ===" -ForegroundColor Yellow
Write-Host "If no crashes were found, try these troubleshooting steps:"
Write-Host "1. Run: .\bin\BusinessApp.exe access_violation"
Write-Host "2. Run: .\bin\BusinessApp.exe stack_overflow"
Write-Host "3. Check if Windows Error Reporting is enabled"
Write-Host "4. Run as Administrator to ensure proper logging"
Write-Host "5. Check Windows Defender or antivirus blocking the application"

Write-Host "`n=== Manual Event Viewer Check ===" -ForegroundColor Yellow
Write-Host "1. Open Event Viewer (eventvwr.msc)"
Write-Host "2. Navigate to: Windows Logs > Application"
Write-Host "3. Click 'Filter Current Log...'"
Write-Host "4. Set Event IDs: 1000, 1001, 1002"
Write-Host "5. Click OK and look for BusinessApp entries"

# "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942
