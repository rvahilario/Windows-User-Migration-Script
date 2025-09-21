@echo off
title Simple Admin Menu
setlocal

::-----------------------------------------
:: Default Administrator account name
::-----------------------------------------
set "ADMIN_NAME=Administrator"

::-----------------------------------------
:: Main Menu
::-----------------------------------------
:main_menu
cls
echo ============================================
echo            Main Menu
echo ============================================
echo 1) Enable/Disable Administrator
echo 2) Copy User Files to Another Drive
echo 3) Delete Old User Data
echo 4) Exit
echo ============================================
choice /c 1234 /n /m "Choose an option (1-4): "
if errorlevel 4 goto exit_script
if errorlevel 3 goto item3
if errorlevel 2 goto item2
if errorlevel 1 goto item1



::-----------------------------------------
:: Item 1 - Manage Administrator Account
::-----------------------------------------
:item1
cls
echo --- Manage Administrator Account ---

:check_admin
:: Check if account exists
net user "%ADMIN_NAME%" >nul 2>&1
if errorlevel 1 (
    echo Could not find account "%ADMIN_NAME%".
    set /p ADMIN_NAME=Please enter the correct admin account name: 
    if "%ADMIN_NAME%"=="" (
        echo No name entered. Returning to main menu.
        pause
        goto main_menu
    )
    goto check_admin
)

:: Show account info
echo.
echo Account info for "%ADMIN_NAME%":
echo ------------------------------------
net user "%ADMIN_NAME%"
echo ------------------------------------
echo.

:: Ask user what to do
echo Choose an action:
echo 1) Enable account
echo 2) Disable account
echo 3) Back to main menu
choice /c 123 /n /m "Enter choice: "
set "ACTION=%errorlevel%"

if "%ACTION%"=="1" (
    net user "%ADMIN_NAME%" /active:yes
    if errorlevel 1 (
        echo Failed to enable account.
    ) else (
        echo Account enabled successfully.
    )
    pause
    goto item1
)

if "%ACTION%"=="2" (
    net user "%ADMIN_NAME%" /active:no
    if errorlevel 1 (
        echo Failed to disable account.
    ) else (
        echo Account disabled successfully.
    )
    pause
    goto item1
)

if "%ACTION%"=="3" goto main_menu
goto item1

::-----------------------------------------
:: Item 2 - Copy User Files and Update Registry
::-----------------------------------------
:item2
cls
echo --- Copy User Files to Another Drive and Update Registry ---
echo.

:: Ask for destination drive letter
set /p DEST_DRIVE=Enter the letter of the destination drive (e.g., D): 
if "%DEST_DRIVE%"=="" (
    echo No drive entered. Returning to main menu.
    pause
    goto main_menu
)

:: Ensure uppercase
set DEST_DRIVE=%DEST_DRIVE:~0,1%
set "DEST_ROOT=%DEST_DRIVE%:\Users"

:: Ask whether to copy files or skip
echo.
echo 1) Copy files from C:\Users to %DEST_ROOT%
echo 2) Skip copying and update registry only
choice /c 12 /n /m "Choose an option: "
set "COPY_OPTION=%errorlevel%"

if "%COPY_OPTION%"=="1" (
    echo Copying files from C:\Users to %DEST_ROOT% ...
    robocopy "C:\Users" "%DEST_ROOT%" /E /COPYALL /XJ /R:0
    if errorlevel 1 (
        echo Warning: Some files may have failed to copy.
    ) else (
        echo File copy completed successfully.
    )
) else (
    echo Skipping file copy, proceeding to update registry...
)

echo.
echo Updating registry paths for Default, ProfilesDirectory, Public...

reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList" /v Default /t REG_SZ /d "%DEST_ROOT%\Default" /f
if errorlevel 1 (echo Failed to update Default path!) else (echo Default path updated successfully.)

reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList" /v ProfilesDirectory /t REG_SZ /d "%DEST_ROOT%" /f
if errorlevel 1 (echo Failed to update ProfilesDirectory!) else (echo ProfilesDirectory updated successfully.)

reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList" /v Public /t REG_SZ /d "%DEST_ROOT%\Public" /f
if errorlevel 1 (echo Failed to update Public path!) else (echo Public path updated successfully.)

echo.
echo Updating ProfileImagePath for all user profiles...

setlocal enabledelayedexpansion

for /f "tokens=*" %%K in ('reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList"') do (
    echo %%K | findstr /i "S-1-5-" >nul
    if errorlevel 0 (
        :: Read ProfileImagePath
        for /f "tokens=2,*" %%A in ('reg query "%%K" /v ProfileImagePath 2^>nul') do set "OLD_PATH=%%B"
        
        if defined OLD_PATH (
            :: Skip system profiles
            echo !OLD_PATH! | findstr /i /c:"%systemroot%\system32\config\systemprofile" /c:"%systemroot%\ServiceProfiles\LocalService" /c:"%systemroot%\ServiceProfiles\NetworkService" >nul
            if errorlevel 1 (
                :: Extract username
                for %%U in ("!OLD_PATH!") do set "USERNAME_NAME=%%~nxU"
                set "NEW_PATH=%DEST_ROOT%\!USERNAME_NAME!"
                reg add "%%K" /v ProfileImagePath /t REG_EXPAND_SZ /d "!NEW_PATH!" /f
                if errorlevel 1 (
                    echo Failed to update !USERNAME_NAME! at %%K
                ) else (
                    echo Updated !USERNAME_NAME! at %%K successfully
                )
            ) else (
                echo Skipping system profile: !OLD_PATH!
            )
        ) else (
            echo No ProfileImagePath found in %%K, skipping...
        )
    )
)

endlocal
echo.
echo All user ProfileImagePaths processed.
pause
goto main_menu

::-----------------------------------------
:: Item 3 - Delete Old User Data (Entire Users Folder)
::-----------------------------------------
:item3
cls
echo --- Delete Old User Data (Entire Users Folder) ---
echo.

:: Show current ProfilesDirectory from registry
for /f "tokens=2,*" %%A in ('reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList" /v ProfilesDirectory 2^>nul') do set "CURRENT_PROFILES_DIR=%%B"

echo Current ProfilesDirectory in registry: %CURRENT_PROFILES_DIR%
echo.

:: Ask for source drive letter
set /p SRC_DRIVE=Enter the letter of the drive containing the Users folder to delete (e.g., C): 
if "%SRC_DRIVE%"=="" (
    echo No drive entered. Returning to main menu.
    pause
    goto main_menu
)

:: Ensure uppercase
set SRC_DRIVE=%SRC_DRIVE:~0,1%
set "SRC_ROOT=%SRC_DRIVE%:\Users"

:: Confirm deletion
echo.
echo WARNING: This will permanently delete the entire folder %SRC_ROOT%!
echo All files will be lost and cannot be recovered.
echo.
choice /c YN /n /m "Do you really want to continue? (Y/N): "
if %errorlevel%==2 (
    echo Deletion cancelled. Returning to main menu...
    pause
    goto main_menu
)

echo.
echo Deleting folder: %SRC_ROOT% ...
rmdir /s /q "%SRC_ROOT%"
if errorlevel 1 (
    echo Failed to delete %SRC_ROOT%
) else (
    echo Folder %SRC_ROOT% deleted successfully.
)

echo.
echo Users folder deletion completed.
pause
goto main_menu

::-----------------------------------------
:: Exit Script
::-----------------------------------------
:exit_script
echo Exiting...
pause
endlocal
exit /b 0
