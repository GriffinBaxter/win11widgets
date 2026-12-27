; ------------------------------------------------------------------------
;  Win11 Widgets for Rainmeter - Weather context menu
; ------------------------------------------------------------------------

[Rainmeter]
ContextTitle="Refresh weather"
ContextAction=[!Refresh]
ContextTitle2="Edit weather settings"
ContextAction2=["#@#Weather\WeatherSettings.ini"]
ContextTitle3="Metric units (°C, km/h)"
ContextAction3=[!WriteKeyValue Variables TemperatureUnit "celsius" #WeatherSettingsPath#][!WriteKeyValue Variables TemperatureSymbol "°C" #WeatherSettingsPath#][!WriteKeyValue Variables WindSpeedUnit "kmh" #WeatherSettingsPath#][!WriteKeyValue Variables WindSpeedSymbol "km/h" #WeatherSettingsPath#][!Refresh]
ContextTitle4="Imperial units (°F, mph)"
ContextAction4=[!WriteKeyValue Variables TemperatureUnit "fahrenheit" #WeatherSettingsPath#][!WriteKeyValue Variables TemperatureSymbol "°F" #WeatherSettingsPath#][!WriteKeyValue Variables WindSpeedUnit "mph" #WeatherSettingsPath#][!WriteKeyValue Variables WindSpeedSymbol "mph" #WeatherSettingsPath#][!Refresh]
