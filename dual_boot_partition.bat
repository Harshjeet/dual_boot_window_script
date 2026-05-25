@echo off
setlocal EnableDelayedExpansion
title EFI Boot Manager
color 0A

:: Check admin privileges
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo =========================================
    echo   RUN THIS SCRIPT AS ADMINISTRATOR
    echo =========================================
    pause
    exit
)

cls
echo =========================================
echo          EFI BOOT MANAGER
echo =========================================
echo.

:: Show partitions
(
echo select disk 0
echo list partition
) > "%temp%\listpart.txt"

echo Showing partitions...
echo.

diskpart /s "%temp%\listpart.txt"

echo.
echo Look for EFI partition
echo Usually 100MB-500MB and marked System
echo.

set /p partnum=Enter EFI partition number: 

:: Mount EFI partition
(
echo select disk 0
echo select partition %partnum%
echo assign letter=R
echo exit
) > "%temp%\mount.txt"

echo.
echo Mounting EFI partition...
diskpart /s "%temp%\mount.txt" >nul

if not exist R:\EFI (
    echo.
    echo EFI folder not found.
    goto cleanup
)

cls
echo =========================================
echo             EFI FOLDERS
echo =========================================
echo.

set count=0

for /d %%F in (R:\EFI\*) do (
    set /a count+=1
    set folder!count!=%%~nxF
    echo !count!. %%~nxF
)

if %count%==0 (
    echo No EFI folders found.
    goto cleanup
)

echo.
set /a cancelnum=count+1

echo %cancelnum%. Cancel Operation

echo.
echo =========================================
echo.

set /p choice=Enter number: 

:: Cancel option
if "%choice%"=="%cancelnum%" (
    echo.
    echo Operation cancelled by user.
    goto cleanup
)

set selected=!folder%choice%!

if "!selected!"=="" (
    echo.
    echo Invalid selection.
    goto cleanup
)

echo.
echo Selected Folder: !selected!
echo.

:: Protect important folders
if /I "!selected!"=="Microsoft" (
    echo ERROR: Microsoft folder cannot be deleted.
    goto cleanup
)

if /I "!selected!"=="Boot" (
    echo ERROR: Boot folder cannot be deleted.
    goto cleanup
)

choice /m "Are you sure you want to delete this folder"

if errorlevel 2 goto cleanup

echo.
echo Deleting R:\EFI\!selected! ...
rd /s /q "R:\EFI\!selected!"

echo.
echo Folder deleted successfully.

:cleanup

echo.
echo Unmounting EFI partition...

(
echo select disk 0
echo select partition %partnum%
echo remove letter=R
echo exit
) > "%temp%\unmount.txt"

diskpart /s "%temp%\unmount.txt" >nul

del "%temp%\listpart.txt" >nul 2>&1
del "%temp%\mount.txt" >nul 2>&1
del "%temp%\unmount.txt" >nul 2>&1

echo.
echo Done.
pause
exit