# Cold Tweaks Analysis and Safe Path

Goal: improve Fortnite FPS, input consistency, and smoothness without using risky Windows changes that can make the PC unstable.

## What I Found

This pack contains a mix of useful tweaks, harmless placebo, and high-risk system edits.

Useful or reasonable:
- Fortnite low graphics settings and Performance Mode style options.
- Disabling Game DVR / background capture if you do not use it.
- Disabling transparency and accessibility hotkey features that can interrupt gameplay.
- Disabling Windows pointer acceleration for consistent mouse movement.
- Using a high performance power plan while gaming.
- Keeping Fortnite low input latency enabled.
- Using Process Lasso only if configured carefully.

Risky or not recommended:
- `0 Start\!BEFORE ANYTHING Disable UAC.reg` disables UAC. This weakens Windows security and is not needed for FPS.
- `6 Registry Tweaks\1 ABDO registry tweaks\85+ Registry Tweaks.bat` changes memory manager values, security mitigation values, service states, maintenance, driver search, GPU preemption, UAC, and network offload. These are too broad and can reduce stability or smoothness.
- `1 Gpu (Nvidia only)\Hidden Reg Tweaks\Advanced Hidden Nvidia Gpu Tweaks.bat` writes many undocumented power/GPU latency values. Most are not proven Fortnite improvements.
- `10 BcdEdit Tweaks\Latency BCD Tweaks.bat` only prints messages and does not actually apply BCD changes. That is good, because timer/BCD tweaks are often worse on modern Windows.
- `4 Clean\1 Clean.bat` deletes broad temp/log locations and has a broken SoftwareDistribution delete command. It can remove useful logs and may fail mid-run.
- `11 Fortnite Optimization\2 Launch Options.txt` previously recommended `-NOTEXTURESTREAMING` and `-LANPLAY`; both are poor defaults for normal Fortnite.

## Recommended Run Order

1. Create a restore point manually in Windows.
2. Run `_Recommended Safe Tweaks\1 Apply Safe Windows Gaming Tweaks.bat` as administrator.
3. Run `_Recommended Safe Tweaks\2 Install Fortnite Optimized Config.ps1` in PowerShell if you want it to copy the optimized Fortnite config into your local Fortnite settings folder.
4. Run `_Recommended Safe Tweaks\10 Apply Aim Input Optimizer.bat` as administrator if you want the original pack's useful aim/input tweaks in a cleaner form.
5. Optional: run `_Recommended Safe Tweaks\4 Start Aggressive Gaming Session.bat` before Fortnite if you want a stronger session cleanup.
6. Use `11 Fortnite Optimization\2 Launch Options.txt` and keep launch options simple.
7. Reboot before testing Fortnite if you applied Windows registry tweaks.
8. After the reboot, run `_Recommended Safe Tweaks\6 Verify Tweaks Installed.bat` to confirm the Windows and Fortnite config values are in place.
9. If you used the aggressive session script, run `_Recommended Safe Tweaks\5 Restore Aggressive Gaming Session.bat` after gaming.

## Aggressive Gaming Session Services

The aggressive session script stops optional services only for the current gaming session and records which ones were running before it touched them. The restore script starts back only the services that were previously running.

Default session stops:
- `WSearch` - Windows Search indexing.
- `SysMain` - prefetch/background usage analysis.
- `Spooler` - printing.
- `DiagTrack` - telemetry.
- `WerSvc` - Windows Error Reporting.
- `MapsBroker` - offline maps.
- `WMPNetworkSvc` - media library sharing.
- `Fax` - fax features.
- `wuauserv` - Windows Update.
- `BITS` - background transfer service.
- `DoSvc` - Delivery Optimization.

Optional prompt-only stops:
- `bthserv` - Bluetooth Support. Skip this if you use Bluetooth mouse, keyboard, headset, or controller.
- `XblAuthManager`, `XblGameSave`, `XboxNetApiSvc` - Xbox app services. Skip these if you use Xbox parties or Xbox-specific game features.

Do not stop these for Fortnite:
- Easy Anti-Cheat / BattlEye services.
- Audio services.
- Network adapter, DHCP, DNS, firewall, or base networking services.
- GPU driver services.
- HID/input services.
- Windows Defender security services.

## Discord-Only Gaming Session

If the PC is around 380-400 processes, the biggest reduction is not Windows services. It is closing whole app ecosystems before Fortnite:
- Browsers and their renderer processes.
- VS Code and terminals.
- Office, Teams, WhatsApp, Outlook background helpers.
- Copilot/background app helpers.
- Google Play Games.
- Ollama/local AI services.
- Optional RGB/peripheral apps if your profiles are stored onboard.

Use `_Recommended Safe Tweaks\7 Audit Processes For Gaming.bat` to create a report of the current process count and biggest process families.

Use `_Recommended Safe Tweaks\12 Start AI Gaming Optimizer.bat` for the current recommended gaming-session agent. It continuously scores running processes and closes non-essential apps that respawn. It keeps HID, GameInput, Bluetooth, Xbox controller, audio, network, GPU, security, Epic/Fortnite, anti-cheat, and Discord protected while targeting browsers, Steam helpers, VS Code, Office, Teams, WhatsApp, local AI apps, shell extras, search surfaces, RGB suites, and update/indexing services.

Older one-shot cleanup scripts are still kept in this folder as fallbacks, but the web app now promotes the AI Gaming Optimizer instead.

Important: getting from roughly 380 processes to 140 may require closing browsers, VS Code, Office, RGB suites, launchers, and background app platforms. It should not be done by killing random `svchost.exe` processes.

## Aim Improvement Reality Check

No registry tweak gives better aim directly. The useful aim improvements are:
- consistent FPS and frame pacing,
- low input latency,
- no mouse acceleration,
- no unexpected keyboard accessibility popups,
- stable sensitivity and polling rate,
- fewer overlays/capture hooks.

The original folder's aim-related scripts were:
- `7 Mouse and Keyboard Optimization\1 Registry\Change MouseDataQueSize.bat`
- `7 Mouse and Keyboard Optimization\1 Registry\Change KeyboardDataQueueSize.bat`
- `7 Mouse and Keyboard Optimization\2 Filter Keys\FilterKeysSetter.exe`
- Fortnite `LowInputLatencyModeIsEnabled=True` and `bDisableMouseAcceleration=True`

The new `10 Apply Aim Input Optimizer.bat` keeps the useful parts in one script: Windows pointer acceleration off, accessibility/input filters off, and mouse/keyboard queue values applied without opening Regedit.

## TM Aim Pack Review

See `TM_AIM_PACK_ANALYSIS.md` for the review of the added `Tm aim pack` folder. The short version: do not integrate it directly. Its useful ideas are already covered safely, and many of its files are risky, misleading, malware/PUP-adjacent, or too close to cheat-style marketing.

Use a frame cap that your PC can hold in fights. For a high-end PC on a 500 Hz monitor, 860 FPS is an aggressive competitive target if it stays stable during fights. Use the 900 FPS range for stress testing, but do not keep 900 if it raises heat, fan noise, or 1% low instability.

## Tweaks I Would Avoid Running

Avoid these unless you fully understand and accept the tradeoffs:
- `0 Start\!BEFORE ANYTHING Disable UAC.reg`
- `6 Registry Tweaks\1 ABDO registry tweaks\85+ Registry Tweaks.bat`
- `1 Gpu (Nvidia only)\Hidden Reg Tweaks\Advanced Hidden Nvidia Gpu Tweaks.bat`
- `10 BcdEdit Tweaks\Latency BCD Tweaks.bat`
- `4 Clean\1 Clean.bat`

The safe scripts in this folder are intentionally smaller and reversible.
