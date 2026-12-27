# Win11 Widgets for Rainmeter

A Windows 11 Fluent redesign and reliability/efficiency fork of Win10 Widgets.

- Original Win10 Widgets by TJ Markham
- Fork maintained upstream by MinhThienDX (`MinhThienDX/win10widgets`)
- Win11 redesign and fork maintained by Griffin Baxter (`GriffinBaxter/win11widgets`)

The skin suite is installed under the root config folder `Win11 Widgets` and targets **Rainmeter 5.0.1+** on **Windows 11**. No third-party plugins, sensor apps, WebNowPlaying, API keys or user-run setup scripts are required.

See [CHANGELOG.md](CHANGELOG.md) for the full list of changes in 2.0.0.

## Preview

![Win11 Widgets dark theme](docs/preview.png)

![Win11 Widgets light theme](docs/preview-light.png)

Dark and light theme previews of the optional starter grid: Date Time, Weather, Volume, CPU, Memory and Disk Space 1.

## Requirements
- Windows 11 (64-bit, as required by Rainmeter 5.0.1)
- Rainmeter 5.0.1 or later
- PowerShell 5.1 (only for the optional maintainer scripts in `scripts/`, which are not part of the `.rmskin` package)

## Installation
### From a built .rmskin package
Download the latest package from [Releases](https://github.com/GriffinBaxter/win11widgets/releases/latest), or build locally with `scripts\Build-Rmskin.ps1` and open `dist\Win11 Widgets_<version>.rmskin` with Rainmeter. The installer includes:
- The `Win11 Widgets` skin folder, including `@Resources\LICENSE.txt` and `@Resources\CREDITS.txt`
- An optional starter layout (`Win11 Widgets Starter`), a 3x2 grid of Medium cards: Date Time, Weather, Volume, CPU, Memory and Disk Space 1

The layout is optional in the installer, nothing is forced if you skip it. Packages define `VariableFiles` so existing shared settings and weather configuration survive reinstalling or upgrading. The packager refuses to build when `WeatherConfigured=1` so personal locations are never embedded in a package.

To create a GitHub release, run `scripts\Build-Rmskin.ps1` and attach `dist\Win11 Widgets_<version>.rmskin` to the release created manually.

### Manually from this repository
Copy the `Win11 Widgets` folder into your Rainmeter Skins folder (normally `Documents\Rainmeter\Skins`), then refresh Rainmeter and load widgets from the Manage window. The `scripts/` folder is maintainer tooling and is not needed to use the skins.

## Configuration
### Global settings: `Win11 Widgets\@Resources\variables.ini`
- Theme colours follow Windows automatically. `ThemePollDivider=30` polls theme and accent Registry values every 30 seconds on 1-second skins. Volume overrides it with `1500` for its 20 ms update loop. Edit the `*ColorDark` / `*ColorLight` values to customise the card surfaces.
- Network units: default bits/sec (`NetworkUnitMultiplier=8`, `NetworkKBUnit=Kb`, `NetworkPerSec=ps`, displaying `Kbps`/`Mbps`/`Gbps`). Right-click Network or Combo to toggle bits/sec or bytes/sec, and `/s` or `ps` suffixes. Both affected loaded configs refresh.
- `CoreCount` (default `0`): `0` auto-detects logical CPU threads from Windows and caps at 16. Set `1`-`16` to force a specific thread count for the CPU Cores widget.
- `MultiDriveDriveCount` and `MultiDriveDrive1..6`: drives shown by the Multi Drive widget. There is no auto-detection, defaults are the program drive, `D:`, and `E:`. Set the count and letters explicitly, up to 6. Right-click the widget and choose **Edit drive list** to open `variables.ini`, or **Refresh**. Missing drives show Drive not available.

### Display scaling and zoom
Rainmeter 5.0 renders skins at each monitor's DPI automatically, so 125%, 150%, and 200% scaling on 4K or mixed-scaling monitors stay crisp without blurry bitmap stretching. Use the skin right-click **Settings > Zoom** menu or Rainmeter's Manage window to zoom a skin from 10% to 500%. Rainmeter 5.0 stores zoom per skin and redraws text and shapes at the new size. Fully covered skins skip redraws and throttle updates to once per minute to save battery, then refresh immediately when uncovered.

### Shared widget settings: `Win11 Widgets\@Resources\Settings\`
- `dateTime.ini`: 12/24-hour time, seconds and suffix preferences shared by every Date Time variant in the config root. Updated by the Date Time right-click menu.
- `disks.ini`: drive selection for the six paired disk slots (`Disk1` through `Disk6`). Each `Disk Space\N` config and its `Performance - Disk\N` partner share `DiskN` across both card types and every size variant. Updated by that slot's drive picker and Auto-select drive.
- Default drives: Slot 1 uses `#PROGRAMDRIVE#`, Slots 2-6 default to `D:`, `E:`, `F:`, `G:`, and `H:`. Missing letters show the Drive not available state.
- Changing a slot drive from either widget writes only that slot's key and refreshes both paired cards if loaded. Combo's Disk column follows `Disk1`.
- The picker lists fixed, network and RAM drives that exist on the current host. Removable/USB and CD drives are not listed or measured.
- There are six pre-built slot pairs, so multiple single-drive cards can run side by side under one `Win11 Widgets` root without duplicating the suite.

### Weather: `Win11 Widgets\@Resources\Weather\WeatherSettings.ini`
Weather is manual-location only. No IP geolocation is used. The repo ships unconfigured (`WeatherConfigured=0`), so widgets show a **Set location** prompt until configured, and failures show **Weather unavailable**.

- `WeatherConfigured`: set to `1` after entering a location
- `WeatherLatitude`, `WeatherLongitude`: decimal degrees (south and west are negative)
- `WeatherLocation`: label shown in widgets
- `TemperatureUnit` (`celsius`/`fahrenheit`), `WindSpeedUnit` (`kmh`/`mph`/`ms`/`kn`), plus their display symbols. Right-click any Weather widget for **Metric units** or **Imperial units** presets. Edit the file manually for mixed temperature/wind units.
- `WeatherUpdateRate`: WebParser ticks at 1 second each while visible (default `900` = 15 minutes)

To configure a location, right-click a Weather widget and choose **Edit weather settings**. Resolve coordinates with the Open-Meteo geocoding API (https://open-meteo.com/en/docs/geocoding-api), enter `WeatherLatitude`, `WeatherLongitude` and `WeatherLocation`, set `WeatherConfigured=1`, then choose **Refresh weather**. Refresh reloads `WeatherSettings.ini` and fetches current conditions.

### Layout Switcher
The Layout Switcher cycles Auto, Layout 1 and Layout 2. Save the current layout as Layout 1 and Layout 2 first from its right-click menu. Auto applies the appropriate layout when the monitor configuration changes and when you explicitly choose Auto. If the target layout has not been saved, the widget shows `?` and its tooltip explains what is missing instead of silently doing nothing. Help is available from the right-click menu.

## Widgets
| Folder | Variants | Notes |
| --- | --- | --- |
| `Date Time` | Large, Medium, Small, Tiny | 12/24-hour and seconds toggles in right-click menu, shared across sizes (seconds shown by default, no leading zero, compact AM/PM) |
| `Volume` | Large, Medium, Small, Tiny | Win10-style device title and plain volume number with the current Windows 11 volume-flyout slider: 4 px rounded rail, accent fill, and solid light circular thumb. Click icon to mute, scroll to change volume, click or drag the bar to set level, right-click to switch output devices |
| `Performance - CPU` | Large, Medium, Small, Tiny | Built-in CPU measure |
| `Performance - GPU` | Large, Medium, Small, Tiny | UsageMonitor GPU alias busiest process/engine instance (`Index=1`), clamped 0-100%; bounded estimate that may differ from Task Manager |
| `Performance - Memory` | Large, Medium, Small, Tiny | Physical memory used/total and percent |
| `Performance - Disk\1..6` | Large, Medium, Small, Tiny | LogicalDisk `% Disk Time` for each nested slot's selected drive. `Performance - Disk\N` shares `DiskN` with `Disk Space\N`, missing drives show Drive not available |
| `Performance - Network` | Large, Medium, Small, Tiny | Dual-line receive/send graph with unit toggles and refreshes Combo after unit changes |
| `Performance - Combo` | Combo (2x3), Combo-Wide, Combo-Thin | All five metrics in one card. Disk follows Slot 1 |
| `Performance - CPU Cores` | Large, Medium | Per-thread utilization, up to 16 threads, auto-detected by default |
| `Disk Space\1..6` | Tiny, Small, Medium, Large | Free/used space for each nested slot's selected drive. `Disk Space\N` shares `DiskN` with `Performance - Disk\N`, missing drives show Drive not available |
| `Multi Drive` | single adaptive skin | Free space + activity for up to 6 configured drives, with per-row Drive not available state and right-click drive-list access |
| `Weather` | ExtraLarge, Large, Medium, Small, Tiny | Open-Meteo current conditions. ExtraLarge and Large add a 5-day outlook. ExtraLarge adds Feels, Humidity and Wind. Set location, Weather unavailable and Metric/Imperial presets |
| `Battery` | Tiny, Small, Medium, Large | On battery, Charging, Fully charged, Plugged in not charging, No battery. Unknown lifetime shows Calculating... |
| `WiFi` | Large, Medium, Small, Tiny | SSID, signal %, connectivity |
| `Lock` | Large, Medium, Small, Tiny | Click to toggle widget dragging lock (uses a full Rainmeter refresh to apply) |
| `Layout Switcher` | Large, Medium, Small, Tiny | Auto/Layout 1/Layout 2 switching and saving, and validates missing layouts |

## Maintainer scripts (`scripts/`, Windows PowerShell 5.1 compatible)
These scripts are for development, QA and packaging. They are not shipped inside the `.rmskin`.

| Script | Purpose |
| --- | --- |
| `Test-Scripts.ps1` | Parses every PowerShell script in `scripts/` with the PowerShell 5.1 parser |
| `Lint-Skins.ps1` | Structural checks only: UTF-8/CRLF encoding, INI syntax, duplicate sections and options, include and `#@#` resource resolution, variable references, MeasureName/MeterStyle references, and version metadata consistency |
| `Build-Rmskin.ps1` | Lints unless skipped, refuses configured weather data, builds atomically to a temporary file, validates metadata, VariableFiles, required entries and footer, then replaces the final `.rmskin` in `dist/` |

Content and design rules that are not enforced by the structural linter are documented in [`docs/DESIGN.md`](docs/DESIGN.md).

Build a package:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\Build-Rmskin.ps1
```

## Development checks
```powershell
powershell -ExecutionPolicy Bypass -File scripts\Test-Scripts.ps1
powershell -ExecutionPolicy Bypass -File scripts\Lint-Skins.ps1
powershell -ExecutionPolicy Bypass -File scripts\Build-Rmskin.ps1 -SkipLint
```

`Lint-Skins.ps1` performs structural checks only. Review the design and content rules in [`docs/DESIGN.md`](docs/DESIGN.md) when changing behaviour, and check the generated `.rmskin` before attaching it to a manual GitHub release. The README preview images in `docs/` are static. Local preview and review-sheet helpers live under the ignored `.local/review/` folder and are not part of the repository or CI.

CI parses all scripts, runs the structural lint and builds and validates the `.rmskin` package on pushes and pull requests. It does not upload artifacts or publish releases. Create a release manually by running `scripts\Build-Rmskin.ps1` and attaching `dist\Win11 Widgets_<version>.rmskin` to a GitHub release. Actions use major version tags and workflow permissions are least-privilege.

Versioning: `version.txt` is the single release version source. Scripts derive version-dependent output where practical, and lint checks metadata against `version.txt`. Do not bump the version for uncommitted work or before a release is confirmed.

## Credits and license
- Original Win10 Widgets: TJ Markham
- Upstream fork: MinhThienDX and contributors
- Win11 redesign and fork: Griffin Baxter
- Weather data: Open-Meteo (https://open-meteo.com/)
- Root `LICENSE` is MIT for MinhThienDX code and Griffin Baxter contributions. `@Resources\LICENSE.txt` travels with the skin package.
- Inherited skin content metadata remains Creative Commons BY-NC-SA 4.0 as declared by the upstream widgets. See `@Resources\CREDITS.txt` for the packaged attribution and licence notice split.
