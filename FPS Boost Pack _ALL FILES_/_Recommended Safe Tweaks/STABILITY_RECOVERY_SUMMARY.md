# Fortnite Stability Recovery Summary

## Executive Summary

The PC initially produced high headline FPS but suffered severe freezes, unstable movement, large FPS drops, and smeared or cluttered motion while building. The hardware was not the limiting problem. The unstable state came from persistent Windows changes, an overactive optimizer, CPU saturation from uncapped rendering, and a Fortnite configuration that rendered below native resolution and reconstructed the image with TAA.

The stable result came from restoring Windows defaults first, removing continuous process and service enforcement, measuring the real CPU/GPU bottleneck, and matching Fortnite to the actual 500 Hz display and available RTX 5080 headroom.

## Original Symptoms

- Fortnite froze or became extremely laggy during sessions.
- Moving caused FPS to fall from roughly 530 to 260.
- Building and rapid camera movement looked cluttered, smeared, or choppy.
- Windows services remained stopped after restarting the PC.
- The optimizer repeatedly stopped processes and services.
- Peak FPS appeared too low for an i9-13900K and RTX 5080.

## System Under Test

- CPU: Intel Core i9-13900K
- GPU: ASUS GeForce RTX 5080 TUF
- Memory: 32 GB DDR5-6000 CL36
- Motherboard: MSI PRO Z790-A MAX WIFI
- Storage: WD Blue SN580 1 TB NVMe
- Primary display: 1920x1080 at 500 Hz
- Secondary displays: 1440x2560 at 144 Hz and 2560x1440 at 144 Hz
- Operating system: Windows 11 Home

## Confirmed Root Causes

### 1. Persistent service startup changes

The optimizer changed selected services to the Disabled startup type instead of stopping them only for the session. Restarting Windows therefore did not restore them.

Observed disabled services included DiagTrack, Spooler, MapsBroker, TrkWks, StiSvc, WpnService, and bthserv.

### 2. Continuous respawn battles

The old optimizer ran a full process and service cycle approximately every six seconds. Logs showed hundreds of cycles and repeated termination of SearchHost, SearchIndexer, TextInputHost, StartMenuExperienceHost, ShellExperienceHost, browser processes, WebViews, and hardware utilities.

Many processes immediately respawned. Windows and the optimizer continuously fought each other, creating avoidable CPU, disk, service-control, and logging activity during gameplay.

### 3. Persistent Fortnite High priority

A registry Image File Execution Options rule forced Fortnite to High priority every time it launched:

    FortniteClient-Win64-Shipping.exe\PerfOptions
    CpuPriorityClass = 3

High priority could starve input, audio, networking, desktop composition, drivers, and asset-delivery work. It increased frame-time risk even when average FPS looked impressive.

### 4. Global scheduler and power overrides

The machine had these non-default changes:

- SystemResponsiveness = 0
- NetworkThrottlingIndex = 0xffffffff
- PowerThrottlingOff = 1
- automatic maintenance disabled
- Ultimate Performance active
- USB selective suspend disabled

These broad changes were not supported by measured Fortnite results and made diagnosis less predictable.

### 5. Uncapped CPU-bound rendering

Fortnite initially used:

    FrameRateLimit=0.000000

Live telemetry showed the RTX 5080 at roughly 46-58 percent utilization while individual CPU threads saturated. GPU temperature and clocks were healthy. This confirmed a Fortnite game-thread bottleneck rather than insufficient GPU performance.

Uncapped rendering raised stationary peak FPS but consumed game-thread headroom. Movement, building, and world streaming then caused larger frame-time changes.

### 6. Incorrect display assumption

The primary display was initially treated as 360 Hz. Windows display-mode inspection proved it was actually running at 1920x1080 at 500 Hz.

### 7. Low internal resolution plus TAA

Fortnite output 1920x1080 but internally rendered at 70 percent:

    DesiredScreenWidth=1344
    DesiredScreenHeight=756
    sg.ResolutionQuality=70
    FortAntiAliasingMethod=TAA

TAA reconstructed a 1344x756 image to 1920x1080, causing temporal blur, ghosting, and visual clutter during rapid movement and building. The RTX 5080 had substantial unused capacity, so this reduction was unnecessary.

## Diagnostic Evidence

### GPU telemetry

During Fortnite:

- utilization: approximately 46-58 percent
- temperature: approximately 40-45 C
- graphics clock: approximately 2.9 GHz
- sampled power: approximately 73-76 W

This ruled out GPU saturation and thermal throttling during the observed tests.

### CPU telemetry

Individual CPU threads reached maximum effective utility. The processor boosted to approximately 5.4-5.5 GHz. Boost behavior was healthy, but Fortnite's busiest threads were the limiting resource.

### Fortnite logs

Fortnite recorded game-thread stalls of approximately 304 ms, 306 ms, and 303 ms. The first two occurred while Juno features and plugins activated. The third coincided with losing focus and changing the swap chain from fullscreen to windowed. These were loading and focus-transition stalls, not GPU overload.

### Recovery result

After Windows service and scheduler recovery, observed peak FPS increased from roughly 530 to approximately 660 and the game immediately felt smoother. This confirmed that the persistent optimizer state was harming performance.

After the recovered Windows state and revised capped Fortnite configuration were in place, the customer reported that the lag was gone.

## Corrective Actions

### Windows recovery

The emergency recovery:

1. Backed up affected service, registry, power, and Fortnite state.
2. Restored services disabled by the optimizer.
3. Started services that normally needed to run.
4. Removed the persistent Fortnite High-priority override.
5. Restored SystemResponsiveness to 20.
6. Restored NetworkThrottlingIndex to 10.
7. Removed PowerThrottlingOff.
8. Removed the automatic-maintenance disable value.
9. Restored the Windows Balanced power plan.
10. Restored USB selective suspend.
11. Backed up Fortnite settings before changing the cap.

### Optimizer redesign

The optimizer was replaced with a recovery-safe session monitor. It no longer disables services, repeatedly stops services, kills respawning Windows processes, forces elevated priorities, or rewrites large logs every few seconds.

Windows now controls process scheduling. The monitor requires no restoration because it changes nothing.

### Safe preset redesign

The safe preset no longer applies global multimedia scheduler overrides, persistent Fortnite priority rules, global power-throttling overrides, maintenance disable values, forced power plans, or USB power overrides.

### Fortnite configuration safety

The installer no longer replaces the complete GameUserSettings.ini when one exists. It backs up and patches a limited set of known values, preserving display, audio, account, input, and newly introduced Fortnite settings.

## Verified Stable Fortnite State

The active file at the time the customer reported that the lag was gone contained:

    ResolutionSizeX=1920
    ResolutionSizeY=1080
    DesiredScreenWidth=1536
    DesiredScreenHeight=864
    FullscreenMode=0
    bUseVSync=False
    bUseDynamicResolution=False
    LowInputLatencyModeIsEnabled=True
    FrameRateLimit=360.000000
    FortAntiAliasingMethod=TAA
    sg.ResolutionQuality=80
    sg.ViewDistanceQuality=1
    sg.AntiAliasingQuality=0
    sg.ShadowQuality=0
    sg.GlobalIlluminationQuality=0
    sg.ReflectionQuality=0
    sg.PostProcessQuality=0
    sg.TextureQuality=0
    sg.EffectsQuality=0
    sg.FoliageQuality=0
    sg.ShadingQuality=0
    sg.LandscapeQuality=0
    PreferredFeatureLevel=es31
    MeshQuality=0

This is the evidence-backed stable baseline. The monitor runs at 500 Hz, but a 360 FPS cap left CPU headroom and produced better reported smoothness than uncapped rendering. A 500 FPS native-resolution profile was proposed as a later motion-clarity experiment, but it was not the configuration verified at the moment stability was reported.

## Why The Stable State Worked

- The 360 FPS cap prevented stationary scenes from consuming all available game-thread capacity.
- An 80 percent internal scale balanced clarity and rendering cost better than the earlier 70 percent state.
- View Distance 1 reduced CPU world-processing pressure.
- Removing High priority let input, audio, networking, drivers, and Windows support threads run normally.
- Removing respawn enforcement eliminated periodic background contention.
- Restoring Windows defaults removed unpredictable scheduler and service interactions.
- Detecting the real 500 Hz mode corrected the display diagnosis, while measurement showed that matching the cap to 500 Hz was not required for stability.
- TAA remained enabled in the verified stable file. It may affect motion clarity, but it was not required to be disabled to eliminate the reported lag.

## Repeatable Recovery Procedure

1. Stop optimization and avoid adding more tweaks.
2. Close Fortnite before changing its configuration.
3. Record service startup types and persistent priority rules.
4. Restore service startup modes and scheduler defaults.
5. Reboot.
6. Test without the optimizer.
7. Detect the real Windows display resolution and refresh rate.
8. Inspect the active GameUserSettings.ini, not only a template.
9. Check native resolution, scale, anti-aliasing, render mode, V-Sync, and cap.
10. Measure GPU utilization, temperature, clocks, and power.
11. Measure per-thread CPU utility and boost behavior.
12. Inspect Fortnite logs for game-thread stalls, loading, focus, and swap-chain changes.
13. Change one layer at a time.
14. Repeat the same map or replay route.
15. Compare average FPS, 1 percent lows, P99 frame time, and frame-time deviation.

## Product Rules From This Incident

1. Session features must not persist service startup changes across reboot.
2. The app must not fight normal Windows process respawning.
3. High priority is not a universal FPS optimization.
4. Peak FPS alone is not evidence of improvement.
5. Every change needs a recovery path first.
6. Detect the real monitor mode instead of trusting assumptions.
7. Treat resolution scaling and temporal AA as motion-clarity settings.
8. Do not leave a powerful GPU idle while low internal resolution damages clarity.
9. Patch known Fortnite keys instead of replacing the full settings file.
10. Success requires FPS, lows, frame times, input feel, and motion clarity to improve together.

## Follow-Up Checks

- Compare PresentMon captures at 360, 480, and 500 FPS.
- Choose the cap using 1 percent lows and P99 frame time.
- Test NVIDIA and Discord overlays disabled.
- Test secondary 144 Hz displays disabled to measure mixed-refresh overhead.
- Review and update the MSI BIOS using the vendor procedure.
- Confirm XMP is active at DDR5-6000 rather than relying on the kit rating.

## Final Outcome

The PC moved from severe freezing, persistent disabled services, approximately 530 peak FPS, and poor motion clarity to a recovered Windows state, approximately 660 observed peak FPS during follow-up testing, and a follow-up configuration that the customer reported as smooth during movement and building.

The decisive lesson is that stability came from removing unproven system interference and correcting the real render path. More aggressive tweaking was not the answer.
