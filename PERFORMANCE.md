# CS2 performance on Windows

At 165 Hz, the screen refreshes every **6.06 ms**. Averages can hide a short pause. Compare the slowest frames in the same scene before keeping a change.

## Persistent settings

| Where | Setting | Why |
| --- | --- | --- |
| CS2 → Video → Advanced | MSAA **4×** | Reduces GPU work compared with 8×. Try 2× if fights still cause spikes. Check distant edges for shimmer. |
| CS2 → Video → Advanced | NVIDIA Reflex **Enabled** | Reduces render queue latency on compatible GPUs. [Boost uses more power](https://www.nvidia.com/en-us/geforce/news/counter-strike-2-released-featuring-nvidia-reflex/) and can cost FPS. |
| [autoexecs2.cfg](autoexecs2.cfg) | `fps_max_ui 120` | Limits menu rendering. The gameplay cap is independent. |
| [autoexecs2.cfg](autoexecs2.cfg) | `cl_hud_telemetry_frametime_show 1` and `cl_hud_telemetry_frametime_poor 16` | Shows an alert for frames over 16 ms. This threshold flags conspicuous stalls and misses smaller dips. |

Keep the display at its intended refresh rate under **Windows Settings → System → Display → Advanced display**. For borderless DX11, check [Optimizations for windowed games](https://support.microsoft.com/en-us/windows/hardware/display-graphics/optimizations-for-windowed-games-in-windows-11) before trying compatibility overrides. Leave process priority and CPU affinity at their defaults.

## Measure a change

1. Warm up a local demo once. Choose a repeatable fight with smoke and several players. Keep the resolution, viewpoint and gameplay cap fixed.
2. With the demo running, open PowerShell in this repository. Run the command below and return to the game within 10 seconds. Avoid menus and Alt+Tab during capture.

   ```powershell
   .\tools\Measure-CS2.ps1 -Seconds 60
   ```

3. For the first comparison, leave Reflex enabled and alternate 4× and 8× MSAA. Run each setting three times. Compare the median **P99ms** (99% of frame intervals were this short or shorter) and **Over16ms** counts for equal durations. Lower is better. If the results overlap, repeat before drawing conclusions.

The [script](tools/Measure-CS2.ps1) uses NVIDIA FrameView's signed copy of [PresentMon](https://github.com/GameTechDev/PresentMon/blob/main/README-ConsoleApplication.md). It saves CSV files under `%LOCALAPPDATA%\CS2-Config\Captures` and exits. It measures the game's presentation intervals. It cannot measure mouse-to-screen latency. Live capture needs Windows trace permissions. If unavailable, analyze an existing PresentMon export with `MsBetweenPresents` using `.\tools\Measure-CS2.ps1 -Csv .\capture.csv`.

## If it still stutters

| Observation | Next test |
| --- | --- |
| Frame times spike during effects or gunfights | Compare 4× and 2× MSAA. If lowering GPU work makes little difference, check CPU load per core, clocks and temperatures in the same scene. |
| Spikes recur at regular intervals | Test one overlay, recorder or background sync app at a time. Restore it if the result stays the same. |
| Players jump while frame times stay steady | Check packet delivery and jitter in **Game → Telemetry**. Test one packet of buffering only if the network graph shows problems. |

## Undo

To undo just the video changes, set MSAA back to **8×** and Reflex to **Disabled**. For a full rollback, close CS2 and restore the original files from the dated folder under `%LOCALAPPDATA%\CS2-Config\Backups` on this PC.

| File | Destination |
| --- | --- |
| `cs2_video.txt` | `Steam\userdata\<account>\730\local\cfg` |
| `autoexecs2.cfg` | `game\csgo\cfg` inside the CS2 installation |

CS2 can save console values between launches. To restore this profile's previous values after replacing the files, run the following in the developer console.

```text
fps_max_ui 200
cl_hud_telemetry_frametime_show 0
cl_hud_telemetry_frametime_poor 74.21123
rate 196608
cl_net_buffer_ticks 0
```
