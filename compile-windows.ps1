# Compile C-based Crash Test
# This will definitely generate Windows Event Log entries

Write-Host "Compiling C-based Crash Test..." -ForegroundColor Green

# Create bin directory if it doesn't exist
if (!(Test-Path "bin")) {
    New-Item -ItemType Directory -Path "bin" | Out-Null
    Write-Host "Created bin directory" -ForegroundColor Yellow
} else {
    # cleanup any existing binaries
    Remove-Item -Path "./bin/*" -Force
}

# Compile with available C compiler
Write-Host "Building C crash executable..." -ForegroundColor Cyan

# Try gcc first (MinGW-w64, Cygwin, or MSYS2)
Write-Host "Trying gcc (MinGW-w64/Cygwin)..." -ForegroundColor Yellow
try {
    # Try to compile resource file using the working format
    Write-Host "Compiling resource file..." -ForegroundColor Gray
    windres --output-format=coff version_info.rc -o JitterBug.res 2>&1 | Write-Host
    if ($LASTEXITCODE -eq 0 -and (Test-Path "JitterBug.res")) {
        Write-Host "✓ Resource file compiled successfully" -ForegroundColor Green
        # Try with resource file
        Write-Host "Linking with resource file..." -ForegroundColor Gray
        gcc -o bin/JitterBug.exe BusinessApp.c JitterBug.res -ladvapi32 2>&1 | Write-Host
        if ($LASTEXITCODE -ne 0) {
            # If resource linking failed, try without resource
            Write-Host "Resource linking failed, trying without resource..." -ForegroundColor Yellow
            gcc -o bin/JitterBug.exe BusinessApp.c -ladvapi32 2>$null
        } else {
            Write-Host "✓ EXE linked with resource file" -ForegroundColor Green
        }
    } else {
        Write-Host "⚠️ Resource compilation failed, compiling without resource..." -ForegroundColor Yellow
        # Compile without resource file
        gcc -o bin/JitterBug.exe BusinessApp.c -ladvapi32 2>$null
    }
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ EXE build successful with gcc" -ForegroundColor Green
        $compiler = "gcc"
    } else {
        throw "gcc failed"
    }
} catch {
    # Try cl (Visual Studio compiler)
    Write-Host "Trying cl (Visual Studio)..." -ForegroundColor Yellow
    try {
        cl /Fe:bin\JitterBug.exe BusinessApp.c 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✓ EXE build successful with cl" -ForegroundColor Green
            $compiler = "cl"
        } else {
            throw "cl failed"
        }
    } catch {
        # Try cross-compiler
        Write-Host "Trying x86_64-w64-mingw32-gcc..." -ForegroundColor Yellow
        try {
            & x86_64-w64-mingw32-gcc -o bin/JitterBug.exe BusinessApp.c -ladvapi32 2>$null
            if ($LASTEXITCODE -eq 0) {
                Write-Host "✓ EXE build successful with x86_64-w64-mingw32-gcc" -ForegroundColor Green
                $compiler = "x86_64-w64-mingw32-gcc"
            } else {
                throw "cross-compiler failed"
            }
        } catch {
            Write-Host "❌ Build failed - no C compiler found" -ForegroundColor Red
            Write-Host "`nPlease install one of the following:" -ForegroundColor Yellow
            Write-Host "1. MinGW-w64: https://www.mingw-w64.org/downloads/"
            Write-Host "2. MSYS2: https://www.msys2.org/"
            Write-Host "3. Visual Studio Build Tools: https://visualstudio.microsoft.com/downloads/"
            Write-Host "4. Cygwin: https://www.cygwin.com/"
            Write-Host "`nAfter installation, restart PowerShell and try again."
            exit 1
        }
    }
}

# Build DLL
Write-Host "`nBuilding C crash DLL..." -ForegroundColor Cyan
try {
    if ($compiler -eq "gcc" -or $compiler -eq "x86_64-w64-mingw32-gcc") {
        # Try to compile DLL resource file first using working format
        Write-Host "Compiling DLL resource file..." -ForegroundColor Gray
        windres --output-format=coff version_info_dll.rc -o JitterCore.res 2>&1 | Write-Host
        if ($LASTEXITCODE -eq 0 -and (Test-Path "JitterCore.res")) {
            Write-Host "✓ DLL resource file compiled successfully" -ForegroundColor Green
            # Try with resource file
            Write-Host "Linking DLL with resource file..." -ForegroundColor Gray
            gcc -shared -o bin/JitterCore.dll BusinessAppDll.c JitterCore.res -ladvapi32 2>&1 | Write-Host
            if ($LASTEXITCODE -ne 0) {
                # If resource compilation failed, try without resource
                Write-Host "DLL resource linking failed, trying without resource..." -ForegroundColor Yellow
                gcc -shared -o bin/JitterCore.dll BusinessAppDll.c -ladvapi32 2>$null
            } else {
                Write-Host "✓ DLL linked with resource file" -ForegroundColor Green
            }
        } else {
            Write-Host "⚠️ DLL resource compilation failed, compiling without resource..." -ForegroundColor Yellow
            # Compile without resource file
            gcc -shared -o bin/JitterCore.dll BusinessAppDll.c -ladvapi32 2>$null
        }
    } else {
        # cl compiler
        cl /LD /Fe:bin\JitterCore.dll BusinessAppDll.c 2>$null
    }
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ DLL build successful" -ForegroundColor Green
    } else {
        Write-Host "⚠️ DLL build failed, continuing with EXE only" -ForegroundColor Yellow
    }
} catch {
    Write-Host "⚠️ DLL build failed, continuing with EXE only" -ForegroundColor Yellow
}

Write-Host "`n=== Build Complete ===" -ForegroundColor Green
Write-Host "Executable: bin\JitterBug.exe" -ForegroundColor Cyan
if (Test-Path "bin\JitterCore.dll") {
    Write-Host "DLL: bin\JitterCore.dll" -ForegroundColor Cyan
} else {
    Write-Host "DLL: Not found" -ForegroundColor Yellow
}

# Build the installer
Write-Host "Building installer..." -ForegroundColor Cyan
Write-Host "This will open the Inno Setup Compiler..." -ForegroundColor Yellow
& 'C:\Program Files (x86)\Inno Setup 6\ISCC.exe' .\Inno\JitterBug.iss
Write-Host "Installer built successfully" -ForegroundColor Green

Write-Host "`n=== Usage Examples ===" -ForegroundColor Yellow
Write-Host "Version info:"
Write-Host "  .\bin\JitterBug.exe -v"
Write-Host "  .\bin\JitterBug.exe dll version"
Write-Host "`nMain program crashes:"
Write-Host "  .\bin\JitterBug.exe main access_violation"
Write-Host "  .\bin\JitterBug.exe main stack_overflow"
Write-Host "  .\bin\JitterBug.exe main divide_by_zero"
Write-Host "  .\bin\JitterBug.exe main true_crash"
Write-Host "`nDLL crashes:"
Write-Host "  .\bin\JitterBug.exe dll access_violation"
Write-Host "  .\bin\JitterBug.exe dll stack_overflow"
Write-Host "  .\bin\JitterBug.exe dll divide_by_zero"
Write-Host "  .\bin\JitterBug.exe dll true_crash"
Write-Host "  .\bin\JitterBug.exe dll normal"
Write-Host "`nRun: .\test_win.ps1 to test all crash types"

# "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942
