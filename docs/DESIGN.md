# Design decisions and skin rules

`scripts\Lint-Skins.ps1` is deliberately limited to structural checks so it does not need updating every time widget behaviour changes. It validates UTF-8 encoding without BOM, CRLF line endings, INI syntax, duplicate sections and options, include and `#@#` resource resolution, variable references, `MeterStyle` and `MeasureName` references, and version metadata consistency against `version.txt`.

The rules below record the content, efficiency and packaging decisions that are reviewed manually or enforced by `scripts\Build-Rmskin.ps1` at package time. Check them when changing widget behaviour, weather, the starter layout or release packaging.

## Updates and polling

- Root skins use hidden-skin throttling: `Update=1000 | Invisible 60000` for every skin except Volume, which uses `Update=20 | Invisible 60000`.
- Do not use fractional or decimal `UpdateDivider` values.
- `@Resources\variables.ini` sets `ThemePollDivider=30` so 1-second skins poll theme and accent Registry values every 30 seconds. Every Volume variant sets `ThemePollDivider=1500` so its 20 ms loop also polls every 30 seconds. Theme and accent measures use `UpdateDivider=#ThemePollDivider#`.
- Use native Rainmeter 5 measures only. Do not use `Plugin=` or `Measure=Plugin`, and do not poll by spawning `reg.exe`, `reg query`, `mshta`, or similar processes.
- Keep these update intervals for the measures below:

| File | Section | Option | Value |
| --- | --- | --- | --- |
| `@Resources\Performance Templates\gpuTemplate.ini` | `MeasureGPUUsage` | `UpdateDivider` | `3` |
| `@Resources\Performance Templates\diskTemplate.ini` | `MeasureDisk` | `UpdateDivider` | `2` |
| `@Resources\Templates\diskSpace.ini` | `MeasureTotalDisk` | `UpdateDivider` | `5` |
| `@Resources\Templates\multiDrive.ini` | `MeasureFreeDisk1` | `UpdateDivider` | `5` |
| `@Resources\Templates\multiDrive.ini` | `MeasureActivity1` | `UpdateDivider` | `3` |
| `@Resources\Templates\wifi.ini` | `MeasureInternetConnectivity` | `UpdateDivider` | `5` |
| `@Resources\Templates\battery.ini` | `MeasureBatteryStatus` | `UpdateDivider` | `10` |
| `@Resources\theme.ini` | `MeasureIsWindowsLightTheme` | `UpdateDivider` | `#ThemePollDivider#` |
| `@Resources\systemColors.ini` | `MeasureWindowsColor` | `UpdateDivider` | `#ThemePollDivider#` |
| `@Resources\Templates\lock.ini` | `MeasureDisableDragging` | `UpdateRate` | `5` |

## Removed widgets, dependencies and legacy workflows

- Do not reference `HWiNFO`, `MSIAfterburner`, `SpeedFan`, `CoreTemp`, `WebNowPlaying`, `Spotify`, or `Cryptometer` anywhere in the skins.
- Do not reference `TWC_Weather` or `Set-WeatherLocation`.
- Keep these removed paths absent: `Win11 Widgets\Spotify`, `Win11 Widgets\Cryptometer`, `Win11 Widgets\Welcome`, and `scripts\Set-WeatherLocation.ps1`.
- Do not reference `.png` assets in skin `.ini` or `.inc` files. Icons and graphics use Segoe Fluent Icons glyphs and native Shape meters.

## Weather

- `@Resources\Weather\WeatherSettings.ini` ships with `WeatherConfigured=0`. The package builder also refuses to build when it is not `0`.
- Keep these settings present in `WeatherSettings.ini`: `WeatherLatitude=`, `WeatherLongitude=`, `WeatherLocation=`, `TemperatureUnit=celsius`, `TemperatureSymbol=`, `WindSpeedUnit=kmh`, and `WindSpeedSymbol=`.
- Do not add these unused settings: `WeatherCountry`, `PrecipitationUnit`, `PrecipitationSymbol`, or `VisibilitySymbol`.
- `@Resources\Weather\weatherMeasures.inc` must enable JSON Pointer parsing with `JsonPointer=1` and must not use `RegExp=` or `StringIndex2=`.
- Refresh weather with the native `[!WebParser:Refetch MeasureWeather]` bang.
- Only request and measure the displayed fields. Do not request or define `is_day`, `precipitation`, `surface_pressure`, `wind_direction`, `visibility`, `sunrise`, `sunset`, `MeasureDay\dText`, or `MeasureCurrent(Pressure|Precip|WindDir|Visibility|Time)`.

## Metadata and versioning

- Every root skin has a `[Metadata]` section with `Name` and `Author`.
- `Metadata License` must be exactly `Creative Commons BY-NC-SA 4.0`.
- `Metadata Version` and `@Resources\variables.ini` `Version` must match `version.txt`. The structural linter checks this consistency.
- Do not define unused `Version1`, `Version2`, or `Version3` values in `variables.ini`.

## Starter layout

`packaging\Win11 Widgets Starter\Rainmeter.ini` is the optional starter layout. `scripts\Build-Rmskin.ps1` still validates it while packaging, even though `scripts\Lint-Skins.ps1` no longer checks it.

- Skin sections must start with `Win11 Widgets\` and reference an existing config folder.
- Each section has a positive integer `Active` index that does not exceed the number of `.ini` variant files in that config folder, sorted by name.
- The selected variant must be a `-Medium` skin.
- The layout contains at least one `Win11 Widgets` section.

## Packaging and releases

`scripts\Build-Rmskin.ps1` is the release workflow. Run it locally, then attach `dist\Win11 Widgets_<version>.rmskin` to a GitHub release created manually.

- Only `.ini`, `.inc`, and `.txt` files are allowed under `Win11 Widgets`, and hidden or backup files are rejected.
- The package metadata includes `Name=Win11 Widgets`, `Version` from `version.txt`, `LoadType=Layout`, `Load=Win11 Widgets Starter`, and `MinimumRainmeter=5.0.1`.
- `VariableFiles` preserves `variables.ini`, `Settings\dateTime.ini`, `Settings\disks.ini`, and `Weather\WeatherSettings.ini`.
- The package must include the weather measures and settings, `LICENSE.txt`, and `CREDITS.txt`, and must contain `WeatherConfigured=0`.
- CI runs `Test-Scripts.ps1`, `Lint-Skins.ps1`, and `Build-Rmskin.ps1` on pushes and pull requests. It does not upload artifacts or publish releases.

## Shared context menus

Date Time, Layout Switcher, Volume, and Weather variants get their context menu actions from shared includes under `Win11 Widgets\@Resources\Templates\Context\`. Each root skin includes the relevant `.inc` file from its `[Rainmeter]` section. Edit the shared include once rather than changing every size variant. Multi Drive has a single skin file, and the Network and disk picker menus already live in their shared templates.
