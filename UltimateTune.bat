@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Ultimate Tune
color 0B

:: Ryzen 7 9800X3D, RTX 4080 Super, 32 GB DDR5-6000, 2 TB SSD + 2 TB HDD.
:: Put Nexora.pow and "Stix Free Powerplan.pow" in this same folder.
:: Save this file as ANSI if you paste it into Notepad.

net session >nul 2>&1
if errorlevel 1 (
    echo.
    echo Run this file as Administrator.
    echo Right-click UltimateTune.bat and choose Run as administrator.
    echo.
    pause
    exit /b 1
)

set "LOG=%~dp0UltimateTune-log.txt"
set "FULL=0"

:Main
cls
echo.
echo  ============================================================
echo    ULTIMATE TUNE
echo    Ryzen 7 9800X3D    RTX 4080 Super    32 GB DDR5-6000
echo    2 TB SSD + 2 TB HDD                 Windows 11
echo  ============================================================
echo.
echo    [1]  PC tweaks         services, Game Bar, visuals, tips
echo    [2]  Power plan        Nexora, Synez, or Stix
echo    [3]  Clean             temp folders and the recycle bin
echo    [4]  Remove apps       Xbox and unused Store apps
echo    [5]  Game tweaks       mouse, HAGS, scheduling
echo    [6]  Security          Defender and Windows Update
echo    [7]  Full run          tweaks, clean, then the choices
echo    [8]  BIOS checklist    EXPO, Resize BAR, C-states
echo.
echo    [Q]  Quit
echo.
set /p choice=  Choose: 
set "choice=!choice: =!"
if "!choice!"=="1" goto Tweaks
if "!choice!"=="2" goto PowerMenu
if "!choice!"=="3" goto Clean
if "!choice!"=="4" goto AppsMenu
if "!choice!"=="5" goto GameMenu
if "!choice!"=="6" goto SecurityMenu
if "!choice!"=="7" goto Full
if "!choice!"=="8" goto Bios
if /i "!choice!"=="Q" exit /b 0
goto Main

:Full
cls
echo.
echo  Full run will:
echo    - create a restore point when Windows allows it
echo    - apply the PC tweaks and stop unused services
echo    - empty temp folders and the recycle bin
echo    - then ask before apps, game tweaks, and security
echo    - then open the power plan menu
echo.
echo  C-states stay on. The page file stays on.
echo  Defender is not touched unless you say Y later.
echo.
set /p confirm=  Type Y to start: 
if /i not "!confirm!"=="Y" goto Main
set "FULL=1"
call :RestorePoint
call :ApplyTweaks
echo.
echo  Hibernation off frees space on the SSD and turns Fast Startup off.
set /p HIBER=  Turn hibernation off? Y or N: 
if /i "!HIBER!"=="Y" powercfg -h off
call :DoClean
echo.
set /p confirm=  Remove unused Store apps too? Y or N: 
if /i "!confirm!"=="Y" call :DoRemoveApps
echo.
set /p confirm=  Apply the safe game pack? Mouse, HAGS, scheduling. Y or N: 
if /i "!confirm!"=="Y" call :GamePack
echo.
set /p confirm=  Turn Defender and Windows Update off? Y or N: 
if /i "!confirm!"=="Y" call :SecurityOff
set "FULL=0"
echo.
echo  Tweaks are in. Pick the power plan next.
pause
goto PowerMenu

:Tweaks
cls
echo.
echo  PC tweaks for this computer.
echo  Print, Bluetooth, and Xbox services will be disabled.
echo  SysMain stays available because you also have a hard disk.
echo  Game Mode stays on. Game Bar capture turns off.
echo  A restore point is created first.
echo.
if "!FULL!"=="1" goto TweaksGo
set /p confirm=  Type Y to apply: 
if /i not "!confirm!"=="Y" goto Main
call :RestorePoint
:TweaksGo
call :ApplyTweaks
echo.
echo  Hibernation off frees space on the SSD and turns Fast Startup off.
echo  Leave it on if you use Hibernate.
set /p HIBER=  Turn hibernation off? Y or N: 
if /i "!HIBER!"=="Y" (
    powercfg -h off
    echo  [OK] Hibernation is off.
    echo [OK] Hibernation off>>"%LOG%"
) else (
    echo  [SKIP] Hibernation was left unchanged.
)
echo.
echo  Restarting Explorer...
taskkill /f /im explorer.exe >nul 2>&1
start explorer.exe
echo.
echo  Done. Reboot once when you leave this menu.
echo  By hand: Startup apps in Task Manager, and uncheck the HDD
echo  in Indexing Options.
echo.
pause
if "!FULL!"=="1" exit /b 0
goto Main

:ApplyTweaks
echo [%date% %time%] PC tweaks>>"%LOG%"
echo.
echo  --- Services ---
call :SetService Spooler disabled "Print Spooler"
call :SetService Fax disabled "Fax"
call :SetService PrintNotify disabled "Print Notify"
call :SetService PrintScanBrokerService disabled "Print Scan Broker"
call :SetService bthserv disabled "Bluetooth Support"
call :SetService BthAvctpSvc disabled "Bluetooth Audio"
call :SetService BTAGService disabled "Bluetooth BTAG"
call :SetService XboxGipSvc disabled "Xbox Accessory"
call :SetService XblAuthManager disabled "Xbox Live Auth"
call :SetService XblGameSave disabled "Xbox Live Game Save"
call :SetService XboxNetApiSvc disabled "Xbox Live Networking"
call :SetService SysMain demand "SysMain"
call :SetService WSearch demand "Windows Search"
call :SetService DiagTrack demand "Telemetry"
call :SetService MapsBroker demand "Downloaded Maps"
call :SetService lfsvc demand "Geolocation"
call :SetService wisvc demand "Windows Insider"
call :SetService TabletInputService demand "Touch Keyboard"
call :SetService RemoteRegistry demand "Remote Registry"
call :SetService WerSvc demand "Error Reporting"
call :SetService icssvc demand "Mobile Hotspot"
call :SetService RetailDemo demand "Retail Demo"
call :SetService PcaSvc demand "Compatibility Assistant"
echo.
echo  --- Settings ---
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" AppCaptureEnabled 0 "Game Bar capture"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" HistoricalCaptureEnabled 0 "Background recording"
call :RegDword "HKCU\System\GameConfigStore" GameDVR_Enabled 0 "Game DVR"
call :RegDword "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" AllowGameDVR 0 "Game DVR policy"
call :RegDword "HKCU\SOFTWARE\Microsoft\GameBar" UseNexusForGameBarEnabled 0 "Game Bar button"
call :RegDword "HKCU\SOFTWARE\Microsoft\GameBar" AutoGameModeEnabled 1 "Game Mode on"
call :RegDword "HKCU\SOFTWARE\Microsoft\GameBar" AllowAutoGameMode 1 "Game Mode allowed"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize" EnableTransparency 0 "Transparency"
call :RegSz "HKCU\Control Panel\Desktop\WindowMetrics" MinAnimate 0 "Window animations"
call :RegDword "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" TaskbarAnimations 0 "Taskbar animations"
call :RegDword "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" ListviewShadow 0 "Icon shadows"
call :RegDword "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" TaskbarDa 0 "Widgets button"
call :RegSz "HKCU\Control Panel\Desktop" MenuShowDelay 0 "Menu delay"
call :RegDword "HKCU\Software\Microsoft\Windows\DWM" EnableAeroPeek 0 "Aero Peek"
call :RegDword "HKLM\SOFTWARE\Policies\Microsoft\Dsh" AllowNewsAndInterests 0 "News and interests"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" SubscribedContent-338389Enabled 0 "Tips"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" SubscribedContent-310093Enabled 0 "Welcome experience"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" SubscribedContent-338388Enabled 0 "Suggested apps"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" SubscribedContent-338393Enabled 0 "Suggested content"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" SubscribedContent-353694Enabled 0 "Suggested content 2"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" SubscribedContent-353696Enabled 0 "Suggested content 3"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" SubscribedContent-338387Enabled 0 "Lock screen tips"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" SoftLandingEnabled 0 "Soft landing tips"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" SystemPaneSuggestionsEnabled 0 "System suggestions"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" SilentInstalledAppsEnabled 0 "Silent app install"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" RotatingLockScreenOverlayEnabled 0 "Lock screen overlay"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" Start_IrisRecommendations 0 "Start recommendations"
call :RegDword "HKLM\SOFTWARE\Policies\Microsoft\Windows\CloudContent" DisableWindowsConsumerFeatures 1 "Consumer suggestions"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" Enabled 0 "Advertising ID"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Privacy" TailoredExperiencesWithDiagnosticDataEnabled 0 "Tailored experiences"
call :RegDword "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" DODownloadMode 0 "Update sharing off"
call :RegDword "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config" DODownloadMode 0 "Delivery Optimization mode"
call :RegDword "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" AllowCloudSearch 0 "Cloud search"
call :RegDword "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" ConnectedSearchUseWeb 0 "Web results in search"
call :RegDword "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" DisableWebSearch 1 "Web search policy"
call :RegDword "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\SearchSettings" IsDynamicSearchBoxEnabled 0 "Search highlights"
call :RegDword "HKLM\SOFTWARE\Microsoft\Windows Search" EnableFindMyFiles 0 "Enhanced file search"
call :RegDword "HKLM\SOFTWARE\Policies\Microsoft\Edge" StartupBoostEnabled 0 "Edge startup boost"
call :RegDword "HKLM\SOFTWARE\Policies\Microsoft\Edge" BackgroundModeEnabled 0 "Edge background mode"
call :RegDword "HKLM\SYSTEM\CurrentControlSet\Control\Remote Assistance" fAllowToGetHelp 0 "Remote assistance"
call :RegDword "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" PublishUserActivities 0 "Activity history"
call :RegDword "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" UploadUserActivities 0 "Activity upload"
call :RegSz "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location" Value Deny "Location access"
exit /b 0

:Clean
cls
echo.
echo  This empties your temp folders and the recycle bin.
echo  Open files are skipped. Windows itself is not removed.
echo  Prefetch and Windows Update files are left alone.
echo.
set /p confirm=  Type Y to clean: 
if /i not "!confirm!"=="Y" goto Main
call :DoClean
echo.
pause
goto Main

:DoClean
echo [%date% %time%] Clean>>"%LOG%"
echo  Cleaning user temp...
del /f /s /q "%TEMP%\*.*" >nul 2>&1
for /d %%D in ("%TEMP%\*") do rd /s /q "%%D" >nul 2>&1
echo  Cleaning Windows temp...
del /f /s /q "C:\Windows\Temp\*.*" >nul 2>&1
for /d %%D in ("C:\Windows\Temp\*") do rd /s /q "%%D" >nul 2>&1
echo  Emptying the recycle bin...
powershell -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue"
echo  [OK] Temp and recycle bin cleaned.
echo [OK] Clean>>"%LOG%"
exit /b 0

:AppsMenu
cls
echo.
echo  [1]  Remove unused apps
echo  [2]  Open Startup apps
echo  [B]  Back
echo.
echo  Removed only if installed: Xbox, Game Bar, Solitaire, News,
echo  Weather, Clipchamp, Mixed Reality, People, 3D Viewer,
echo  Your Phone, Feedback Hub, Tips, Groove, Movies, To Do, Teams.
echo  Photos, Camera, Calculator, Store, and Paint stay.
echo.
set /p choice=  Choose: 
set "choice=!choice: =!"
if "!choice!"=="1" goto RemoveApps
if "!choice!"=="2" goto StartupApps
if /i "!choice!"=="B" goto Main
goto AppsMenu

:RemoveApps
set /p confirm=  Type Y to remove those apps: 
if /i not "!confirm!"=="Y" goto AppsMenu
call :RestorePoint
call :DoRemoveApps
echo.
pause
goto AppsMenu

:DoRemoveApps
echo  Removing apps that are installed...
powershell -NoProfile -ExecutionPolicy Bypass -Command "foreach ($n in @('*XboxGamingOverlay*','*XboxGameOverlay*','*Xbox.TCUI*','*XboxIdentityProvider*','*XboxSpeechToTextOverlay*','*GamingApp*','*XboxApp*','*BingNews*','*BingWeather*','*SolitaireCollection*','*MixedReality.Portal*','*Microsoft.People*','*Microsoft3DViewer*','*YourPhone*','*WindowsFeedbackHub*','*Getstarted*','*Clipchamp*','*ZuneMusic*','*ZuneVideo*','*Todos*','*PowerAutomateDesktop*','*MicrosoftTeams*')) { Get-AppxPackage $n -ErrorAction SilentlyContinue | Remove-AppxPackage -ErrorAction SilentlyContinue }"
echo  [OK] Unused apps removed. Restore any of them from the Microsoft Store.
echo [OK] Apps>>"%LOG%"
exit /b 0

:StartupApps
start taskmgr.exe
echo  In Task Manager open Startup apps and turn off what you do not use.
echo  Leave audio, mouse, and NVIDIA items on.
pause
goto AppsMenu

:GameMenu
cls
echo.
echo  Tuned for a 9800X3D and an RTX 4080 Super.
echo  C-states are not touched. This CPU boosts worse with them off.
echo.
echo  [1]  Safe game pack      mouse, HAGS on, scheduling
echo  [2]  Mouse acceleration off
echo  [3]  Mouse acceleration back to Windows default
echo  [4]  GPU scheduling on   HAGS, reboot after
echo  [5]  GPU scheduling off
echo  [6]  Input queue 20      lower latency, reboot after
echo  [7]  Input queue 100     Windows default
echo  [8]  Faster shutdown     apps get less time to save
echo  [B]  Back
echo.
set /p choice=  Choose: 
set "choice=!choice: =!"
if "!choice!"=="1" goto GamePackAsk
if "!choice!"=="2" goto MouseOff
if "!choice!"=="3" goto MouseOn
if "!choice!"=="4" goto HagsOn
if "!choice!"=="5" goto HagsOff
if "!choice!"=="6" goto QueueLow
if "!choice!"=="7" goto QueueDef
if "!choice!"=="8" goto FastExit
if /i "!choice!"=="B" goto Main
goto GameMenu

:GamePackAsk
set /p confirm=  Type Y to apply the safe game pack: 
if /i not "!confirm!"=="Y" goto GameMenu
call :RestorePoint
call :GamePack
echo  Reboot so HAGS can start.
pause
goto GameMenu

:GamePack
call :MouseOffQuiet
call :HagsOnQuiet
call :SchedQuiet
echo  [OK] Safe game pack applied.
echo [OK] Game pack>>"%LOG%"
exit /b 0

:MouseOff
call :MouseOffQuiet
echo  [OK] Pointer acceleration is off.
pause
goto GameMenu

:MouseOffQuiet
reg add "HKCU\Control Panel\Mouse" /v MouseSpeed /t REG_SZ /d 0 /f >nul
reg add "HKCU\Control Panel\Mouse" /v MouseThreshold1 /t REG_SZ /d 0 /f >nul
reg add "HKCU\Control Panel\Mouse" /v MouseThreshold2 /t REG_SZ /d 0 /f >nul
exit /b 0

:MouseOn
reg add "HKCU\Control Panel\Mouse" /v MouseSpeed /t REG_SZ /d 1 /f >nul
reg add "HKCU\Control Panel\Mouse" /v MouseThreshold1 /t REG_SZ /d 6 /f >nul
reg add "HKCU\Control Panel\Mouse" /v MouseThreshold2 /t REG_SZ /d 10 /f >nul
echo  [OK] Pointer acceleration is back to the Windows default.
pause
goto GameMenu

:HagsOn
call :HagsOnQuiet
echo  [OK] HAGS is on. Reboot. If a game stutters, choose 5.
pause
goto GameMenu

:HagsOnQuiet
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /t REG_DWORD /d 2 /f >nul
exit /b 0

:HagsOff
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /t REG_DWORD /d 1 /f >nul
echo  [OK] HAGS is off. Reboot.
pause
goto GameMenu

:QueueLow
echo  20 is the lowest this menu will set. Lower values drop clicks.
set /p confirm=  Type Y to set mouse and keyboard queue to 20: 
if /i not "!confirm!"=="Y" goto GameMenu
reg add "HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" /v MouseDataQueueSize /t REG_DWORD /d 20 /f >nul
reg add "HKLM\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" /v KeyboardDataQueueSize /t REG_DWORD /d 20 /f >nul
echo  [OK] Queue set to 20. Reboot.
pause
goto GameMenu

:QueueDef
reg add "HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" /v MouseDataQueueSize /t REG_DWORD /d 100 /f >nul
reg add "HKLM\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" /v KeyboardDataQueueSize /t REG_DWORD /d 100 /f >nul
echo  [OK] Queue set back to 100. Reboot.
pause
goto GameMenu

:FastExit
echo  Open programs get about 3 seconds to save when you shut down.
set /p confirm=  Type Y to apply: 
if /i not "!confirm!"=="Y" goto GameMenu
reg add "HKCU\Control Panel\Desktop" /v AutoEndTasks /t REG_SZ /d 1 /f >nul
reg add "HKCU\Control Panel\Desktop" /v HungAppTimeout /t REG_SZ /d 3000 /f >nul
reg add "HKCU\Control Panel\Desktop" /v WaitToKillAppTimeout /t REG_SZ /d 3000 /f >nul
reg add "HKLM\SYSTEM\CurrentControlSet\Control" /v WaitToKillServiceTimeout /t REG_SZ /d 3000 /f >nul
echo  [OK] Shutdown timers set.
pause
goto GameMenu

:SchedQuiet
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v NetworkThrottlingIndex /t REG_DWORD /d 4294967295 /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v SystemResponsiveness /t REG_DWORD /d 10 /f >nul
exit /b 0

:SecurityMenu
cls
echo.
echo  Defender and Windows Update cannot be deleted.
echo  Windows puts the files back. This only switches them off.
echo  With both off you get no antivirus and no security patches.
echo.
echo  [1]  Turn both off
echo  [2]  Turn both back on
echo  [B]  Back
echo.
set /p choice=  Choose: 
set "choice=!choice: =!"
if "!choice!"=="1" goto SecurityAsk
if "!choice!"=="2" goto SecurityOn
if /i "!choice!"=="B" goto Main
goto SecurityMenu

:SecurityAsk
echo.
echo  Turn Tamper Protection off first, or Defender ignores this.
echo  Windows Security, Virus and threat protection, Manage settings.
set /p confirm=  Type Y to turn both off: 
if /i not "!confirm!"=="Y" goto SecurityMenu
call :SecurityOff
pause
goto SecurityMenu

:SecurityOff
set "TAMPER=unknown"
for /f "delims=" %%T in ('powershell -NoProfile -Command "try { (Get-MpComputerStatus).IsTamperProtected } catch { 'unknown' }"') do set "TAMPER=%%T"
if /i "!TAMPER!"=="True" (
    echo  Tamper Protection is still on. Defender will ignore this.
    echo  Turn it off in Windows Security, then run this again.
    start windowsdefender:
    exit /b 1
)
powershell -NoProfile -Command "Set-MpPreference -DisableRealtimeMonitoring $true; Set-MpPreference -DisableBehaviorMonitoring $true; Set-MpPreference -DisableBlockAtFirstSeen $true; Set-MpPreference -DisableIOAVProtection $true; Set-MpPreference -DisableScriptScanning $true"
sc config wuauserv start= disabled >nul 2>&1
sc config UsoSvc start= disabled >nul 2>&1
sc stop wuauserv >nul 2>&1
sc stop UsoSvc >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v NoAutoUpdate /t REG_DWORD /d 1 /f >nul
echo  [OK] Real-time protection is off. Windows Update will not install by itself.
echo  Windows can turn Defender back on after a reboot.
echo [OK] Security off>>"%LOG%"
exit /b 0

:SecurityOn
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v NoAutoUpdate /f >nul 2>&1
sc config wuauserv start= demand >nul 2>&1
sc config UsoSvc start= demand >nul 2>&1
sc start wuauserv >nul 2>&1
sc start UsoSvc >nul 2>&1
powershell -NoProfile -Command "Set-MpPreference -DisableRealtimeMonitoring $false; Set-MpPreference -DisableBehaviorMonitoring $false; Set-MpPreference -DisableBlockAtFirstSeen $false; Set-MpPreference -DisableIOAVProtection $false; Set-MpPreference -DisableScriptScanning $false"
echo  [OK] Both are set back to normal. Turn Tamper Protection on again.
pause
goto SecurityMenu

:PowerMenu
cls
echo.
echo  Pick ONE power plan. Every other plan will be deleted.
echo  Put Nexora.pow and Stix Free Powerplan.pow next to this file.
echo  Synez is downloaded only if you pick it.
echo  Afterward the hard disk is set to never spin down.
echo.
echo  [1]  Nexora
echo  [2]  Synez
echo  [3]  Stix Free
echo  [B]  Back
echo.
echo  Undo later with:  powercfg -restoredefaultschemes
echo  That brings Balanced back and removes the custom plan.
echo.
set /p pp=  Choose: 
set "pp=!pp: =!"
if /i "!pp!"=="B" goto Main
if "!pp!"=="1" goto PickNexora
if "!pp!"=="2" goto PickSynez
if "!pp!"=="3" goto PickStix
goto PowerMenu

:PickNexora
set "PLAN=Nexora"
set "POW=%~dp0Nexora.pow"
set "KEEP=11111111-1111-1111-1111-111111111111"
goto AskPower

:PickSynez
set "PLAN=Synez"
set "POW=%TEMP%\Synez_Public_Power.pow"
set "KEEP=22222222-2222-2222-2222-222222222222"
goto AskPower

:PickStix
set "PLAN=Stix Free"
set "POW=%~dp0Stix Free Powerplan.pow"
set "KEEP=33333333-3333-3333-3333-333333333333"
goto AskPower

:AskPower
echo.
echo  You chose !PLAN!. All other power plans will be deleted.
set /p confirm=  Type Y to continue: 
if /i not "!confirm!"=="Y" goto PowerMenu
if "!pp!"=="2" goto DownloadSynez
goto HaveFile

:DownloadSynez
echo  Downloading Synez...
curl -L --fail -o "%POW%" "https://github.com/synez-os/power-synez/raw/refs/heads/main/Synez_Public_Power.pow"
if errorlevel 1 (
    echo  Download failed. Nothing was deleted.
    pause
    goto PowerMenu
)

:HaveFile
if exist "%POW%" goto ImportPlan
echo  Missing file:
echo  %POW%
pause
goto PowerMenu

:ImportPlan
echo  Importing !PLAN!...
powercfg /list | find /i "%KEEP%" >nul
if not errorlevel 1 goto ActivatePlan
powercfg -import "%POW%" %KEEP%
if not errorlevel 1 goto ActivatePlan
echo  Import failed. Nothing was deleted.
pause
goto PowerMenu

:ActivatePlan
powercfg -setactive %KEEP%
if not errorlevel 1 goto DeletePlans
echo  Could not activate !PLAN!. Nothing was deleted.
pause
goto PowerMenu

:DeletePlans
echo  Deleting every other power plan...
powershell -NoProfile -ExecutionPolicy Bypass -Command "powercfg /list | ForEach-Object { if ($_ -match '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})') { $g=$Matches[1]; if ($g.ToLower() -ne $env:KEEP.ToLower()) { Write-Output ('Deleting ' + $g); powercfg -delete $g | Out-Null } } }"
powercfg /change disk-timeout-ac 0 >nul 2>&1
powercfg /change disk-timeout-dc 0 >nul 2>&1
echo  [OK] !PLAN! is active. The hard disk will not spin down.
echo.
powercfg /getactivescheme
echo.
powercfg /list
echo.
pause
goto Main

:Bios
cls
echo.
echo  BIOS checklist for this PC. This menu cannot change the BIOS.
echo.
echo  1. Turn EXPO on so the DDR5 runs at 6000, not 4800 or 5200.
echo  2. Turn Resize BAR and Above 4G Decoding on for the 4080 Super.
echo  3. Leave Global C-states ON. A 9800X3D boosts worse with them off.
echo  4. Install the newest AMD chipset driver and the newest NVIDIA driver.
echo  5. In NVIDIA Control Panel set Power management to
echo     Prefer maximum performance for each game, not for the whole desktop.
echo  6. Leave the Windows page file on System managed.
echo.
pause
goto Main

:RestorePoint
echo  Creating a restore point. This can take a minute...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Checkpoint-Computer -Description 'Ultimate Tune' -RestorePointType 'MODIFY_SETTINGS'"
if errorlevel 1 (
    echo  [WARN] No restore point. System Restore may be off.
) else (
    echo  [OK] Restore point created.
)
exit /b 0

:SetService
set "svc=%~1"
set "mode=%~2"
set "name=%~3"
sc query "!svc!" >nul 2>&1
if errorlevel 1 (
    echo  [SKIP] !name!
    goto :eof
)
sc config "!svc!" start= !mode! >nul
if errorlevel 1 (
    echo  [FAIL] !name!
    goto :eof
)
sc stop "!svc!" >nul 2>&1
echo  [OK] !name! set to !mode!
echo [OK] !name! !mode!>>"%LOG%"
goto :eof

:RegDword
reg add "%~1" /v "%~2" /t REG_DWORD /d %~3 /f >nul
if errorlevel 1 (
    echo  [FAIL] %~4
) else (
    echo  [OK] %~4
)
goto :eof

:RegSz
reg add "%~1" /v "%~2" /t REG_SZ /d "%~3" /f >nul
if errorlevel 1 (
    echo  [FAIL] %~4
) else (
    echo  [OK] %~4
)
goto :eof
