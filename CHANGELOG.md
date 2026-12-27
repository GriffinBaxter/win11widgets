# Changelog

Notable changes to Win11 Widgets are documented here.

## 2.0.0

### Added

- **CPU Cores** widget with per-logical-thread utilization, auto-detecting logical processors (`CoreCount=0`, capped at 16) with a manual override for up to 16 threads and extra rows hidden. Runs alongside the normal CPU widget.
- **Multi Drive** widget with free-space bars and activity percentages for up to 6 drives, configured with `MultiDriveDriveCount` and `MultiDriveDrive1..6` in `variables.ini`. Right-click to open the drive list or refresh.
- Six paired drive slots (`Win11 Widgets\Disk Space\1..6` and `Win11 Widgets\Performance - Disk\1..6`) sharing each slot's selected drive. Combo follows Slot 1.

### Changed

- Windows 11 Fluent redesign with flat Shape-based cards, a subtle 1 px border and translucent surfaces. `CardRadius=0` by default so widgets tile seamlessly in grids. Set a radius in `variables.ini` if you space widgets apart.
- Segoe UI Variable typography, Fluent glyph icons and Shape-based clean graphs.
- Automatic Windows light/dark theme and accent colour sync, polling the Registry every 30 seconds with native measures instead of per-tick process spawning.
- Native Rainmeter 5.0 high-DPI rendering and zoom: skins follow each monitor's display scaling and redraw sharply on 4K or mixed-scaling setups, with built-in 10%-500% skin zoom.
- Progress bars and sliders use Windows 11 rounded rails and caps with accent fills across Volume, Disk Space, Multi Drive and CPU Cores.
- Standard card width is 361 px. Variant names map to fixed heights on every widget: Tiny 62 px, Small 90 px, Medium 117 px, Large 165 px, ExtraLarge 212 px.
- Each skin pins `SkinWidth` and `SkinHeight` to its card variables so grids line up exactly and hidden meters cannot expand windows.
- Dark card surfaces use a near-black translucent tone (16,16,16,232) with darker recessed graph wells while keeping the Windows 11 flat border and accent styling.
- Variable-driven sizes, safe clipping and larger Combo spacing reduce overflow at scaled resolutions and high-DPI displays.
- Removed 10 Hz / 50 Hz polling. Every skin except Volume uses `Update=1000 | Invisible 60000`. Volume uses `Update=20 | Invisible 60000` with a 1-tick divider for responsive scrolling and immediate updates on click, drag and scroll.
- Fully covered or off-screen widgets skip redraws and update once per minute, then resume immediately when visible.
- Migrated legacy plugin syntax to native Rainmeter 5.0 built-in measures: `UsageMonitor`, `Power`, `Audio` and `RunCommand`.
- Weather uses Rainmeter 5.0 WebParser JSON Pointer parsing and `!WebParser:Refetch`. Only displayed Open-Meteo fields are requested. Refresh weather reloads settings from `WeatherSettings.ini`, and network, JSON or incomplete-data failures show a clear Weather unavailable state.
- Weather setup and preferences are self-contained in the skin suite, with no user-facing repository setup script.
- Missing drives show an explicit muted Drive not available state in Disk Space, Performance - Disk and Multi Drive instead of zero readings.
- Disk picker targets fixed, network and RAM drives. Removable/USB and CD drives are excluded by design.
- Date Time and Disk preferences are shared across all size variants in each config root, so switching sizes no longer resets them.
- Shared preferences refresh affected loaded configs. Changing network units refreshes Network and Combo, and disk picker changes refresh both cards in the selected slot.
- GPU usage uses the busiest UsageMonitor GPU process/engine instance (`Index=1`), clamped to 0-100%, as a bounded estimate rather than summing every GPU engine. It can under-report when several processes share the busiest engine, so it will not always match Task Manager's aggregate GPU figure.
- Unused Multi Drive slots and CPU Cores measures are disabled until enabled by their configured count. Network unit switching only runs when the active unit band changes.
- Lock toggles global dragging with the required Rainmeter refresh and checks external changes every 5 seconds.

### Removed

- `Spotify` widget, which depended on WebNowPlaying and is not part of this fork's scope.
- `Cryptometer` widget, which used the dead CoinMarketCap v1 API.
- `Welcome` widget, an onboarding panel. Setup steps live in the README.
- Old PNG weather icon packs and drawn bitmap gauges.
- `Set-WeatherLocation.ps1` helper. Weather setup is handled inside the installed skin suite.
- All third-party temperature/fan sensor support (SpeedFan, HWiNFO, CoreTemp, MSI Afterburner). CPU and GPU show usage only, with no missing-plugin errors or optional app installs.
