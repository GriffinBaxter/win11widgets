; ------------------------------------------------------------------------
;  Win11 Widgets for Rainmeter - Open-Meteo weather measures
;  API key not required. Location comes from WeatherSettings.ini.
;  Uses Rainmeter 5.0 WebParser JSON Pointer parsing.
; ------------------------------------------------------------------------

[MeasureWeather]
Measure=WebParser
URL=https://api.open-meteo.com/v1/forecast?latitude=#WeatherLatitude#&longitude=#WeatherLongitude#&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m&daily=weather_code,temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=5&temperature_unit=#TemperatureUnit#&wind_speed_unit=#WindSpeedUnit#
JsonPointer=1
UpdateRate=#WeatherUpdateRate#
Disabled=1
FinishAction=[!SetOption CurrentText Text "%1"][!UpdateMeasureGroup WeatherData][!EnableMeasure MeasureWeatherValid][!UpdateMeasure MeasureWeatherValid][!UpdateMeterGroup WeatherMeters][!Redraw]
OnConnectErrorAction=[!HideMeterGroup WeatherMeters][!SetOption WeatherStateTitle Text "Weather unavailable"][!SetOption WeatherStateSubtitle Text "Check connection or right-click to refresh"][!ShowMeterGroup WeatherState][!Redraw]
OnRegExpErrorAction=[!HideMeterGroup WeatherMeters][!SetOption WeatherStateTitle Text "Weather unavailable"][!SetOption WeatherStateSubtitle Text "Try refreshing from the right-click menu"][!ShowMeterGroup WeatherState][!Redraw]

[MeasureWeatherState]
Measure=Calc
Formula=#WeatherConfigured#
UpdateDivider=-1
IfConditionMode=1
IfCondition=MeasureWeatherState = 0
IfTrueAction=[!DisableMeasure MeasureWeather][!SetOption WeatherStateTitle Text "Set location"][!SetOption WeatherStateSubtitle Text "Right-click to edit weather settings"][!HideMeterGroup WeatherMeters][!ShowMeterGroup WeatherState][!Redraw]
IfCondition2=MeasureWeatherState = 1
IfTrueAction2=[!EnableMeasure MeasureWeather][!HideMeterGroup WeatherState][!ShowMeterGroup WeatherMeters][!WebParser:Refetch MeasureWeather][!UpdateMeasure MeasureWeather][!Redraw]

[MeasureCurrentTemp]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/current/temperature_2m
Group=WeatherData
UpdateDivider=-1

[MeasureCurrentFeels]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/current/apparent_temperature
Group=WeatherData
UpdateDivider=-1

[MeasureCurrentHumidity]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/current/relative_humidity_2m
Group=WeatherData
UpdateDivider=-1

[MeasureCurrentCode]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/current/weather_code
Group=WeatherData
UpdateDivider=-1

[MeasureCurrentWind]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/current/wind_speed_10m
Group=WeatherData
UpdateDivider=-1

[MeasureDay1Code]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/weather_code/0
Group=WeatherData
UpdateDivider=-1

[MeasureDay1Max]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/temperature_2m_max/0
Group=WeatherData
UpdateDivider=-1

[MeasureDay1Min]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/temperature_2m_min/0
Group=WeatherData
UpdateDivider=-1

[MeasureDay1DateRaw]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/time/0
Group=WeatherData
UpdateDivider=-1

[MeasureDay2Code]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/weather_code/1
Group=WeatherData
UpdateDivider=-1

[MeasureDay2Max]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/temperature_2m_max/1
Group=WeatherData
UpdateDivider=-1

[MeasureDay2Min]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/temperature_2m_min/1
Group=WeatherData
UpdateDivider=-1

[MeasureDay2DateRaw]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/time/1
Group=WeatherData
UpdateDivider=-1

[MeasureDay3Code]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/weather_code/2
Group=WeatherData
UpdateDivider=-1

[MeasureDay3Max]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/temperature_2m_max/2
Group=WeatherData
UpdateDivider=-1

[MeasureDay3Min]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/temperature_2m_min/2
Group=WeatherData
UpdateDivider=-1

[MeasureDay3DateRaw]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/time/2
Group=WeatherData
UpdateDivider=-1

[MeasureDay4Code]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/weather_code/3
Group=WeatherData
UpdateDivider=-1

[MeasureDay4Max]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/temperature_2m_max/3
Group=WeatherData
UpdateDivider=-1

[MeasureDay4Min]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/temperature_2m_min/3
Group=WeatherData
UpdateDivider=-1

[MeasureDay4DateRaw]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/time/3
Group=WeatherData
UpdateDivider=-1

[MeasureDay5Code]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/weather_code/4
Group=WeatherData
UpdateDivider=-1

[MeasureDay5Max]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/temperature_2m_max/4
Group=WeatherData
UpdateDivider=-1

[MeasureDay5Min]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/temperature_2m_min/4
Group=WeatherData
UpdateDivider=-1

[MeasureDay5DateRaw]
Measure=WebParser
URL=[MeasureWeather]
JsonPointer=/daily/time/4
Group=WeatherData
UpdateDivider=-1

[MeasureWeatherValid]
Measure=String
String="[MeasureCurrentTemp]|[MeasureCurrentFeels]|[MeasureCurrentHumidity]|[MeasureCurrentWind]|[MeasureDay1Code]|[MeasureDay1Max]|[MeasureDay1Min]|[MeasureDay1DateRaw]|[MeasureDay2Code]|[MeasureDay2Max]|[MeasureDay2Min]|[MeasureDay2DateRaw]|[MeasureDay3Code]|[MeasureDay3Max]|[MeasureDay3Min]|[MeasureDay3DateRaw]|[MeasureDay4Code]|[MeasureDay4Max]|[MeasureDay4Min]|[MeasureDay4DateRaw]|[MeasureDay5Code]|[MeasureDay5Max]|[MeasureDay5Min]|[MeasureDay5DateRaw]"
UpdateDivider=-1
Disabled=1
DynamicVariables=1
IfMatchMode=1
IfMatch=^(\|.*|.*\|$|.*\|\|.*)$
IfMatchAction=[!HideMeterGroup WeatherMeters][!SetOption WeatherStateTitle Text "Weather unavailable"][!SetOption WeatherStateSubtitle Text "Try refreshing from the right-click menu"][!ShowMeterGroup WeatherState][!Redraw]
IfNotMatchAction=[!EnableMeasureGroup WeatherHelpers][!UpdateMeasureGroup WeatherHelpers][!HideMeterGroup WeatherState][!ShowMeterGroup WeatherMeters][!Redraw]

[MeasureCurrentText]
Measure=String
String=[MeasureCurrentCode]
RegExpSubstitute=1
Substitute="^45$":"Fog","^3$":"Overcast","^85$":"Snow showers","^66$":"Freezing rain","^48$":"Rime fog","^80$":"Light showers","^55$":"Dense drizzle","^65$":"Heavy rain","^99$":"Thunderstorm","^61$":"Light rain","^56$":"Freezing drizzle","^0$":"Clear sky","^96$":"Thunderstorm","^75$":"Heavy snow","^57$":"Freezing drizzle","^71$":"Light snow","^53$":"Drizzle","^95$":"Thunderstorm","^63$":"Rain","^82$":"Heavy showers","^77$":"Snow grains","^81$":"Showers","^73$":"Snow","^51$":"Light drizzle","^2$":"Partly cloudy","^1$":"Mainly clear","^86$":"Heavy snow showers","^67$":"Freezing rain"
Group=WeatherHelpers
UpdateDivider=-1
DynamicVariables=1

Disabled=1

[MeasureCurrentGlyph]
Measure=String
String=[MeasureCurrentCode]
RegExpSubstitute=1
Substitute="^45$":"🌫","^3$":"☁","^85$":"🌨","^66$":"🌧","^48$":"🌫","^80$":"🌧","^55$":"🌧","^65$":"🌧","^99$":"⛈","^61$":"🌧","^56$":"🌧","^0$":"☀","^96$":"⛈","^75$":"🌨","^57$":"🌧","^71$":"🌨","^53$":"🌧","^95$":"⛈","^63$":"🌧","^82$":"🌧","^77$":"🌨","^81$":"🌧","^73$":"🌨","^51$":"🌧","^2$":"⛅","^1$":"⛅","^86$":"🌨","^67$":"🌧"
Group=WeatherHelpers
UpdateDivider=-1
DynamicVariables=1

Disabled=1

[MeasureDay1Glyph]
Measure=String
String=[MeasureDay1Code]
RegExpSubstitute=1
Substitute="^45$":"🌫","^3$":"☁","^85$":"🌨","^66$":"🌧","^48$":"🌫","^80$":"🌧","^55$":"🌧","^65$":"🌧","^99$":"⛈","^61$":"🌧","^56$":"🌧","^0$":"☀","^96$":"⛈","^75$":"🌨","^57$":"🌧","^71$":"🌨","^53$":"🌧","^95$":"⛈","^63$":"🌧","^82$":"🌧","^77$":"🌨","^81$":"🌧","^73$":"🌨","^51$":"🌧","^2$":"⛅","^1$":"⛅","^86$":"🌨","^67$":"🌧"
Group=WeatherHelpers
UpdateDivider=-1
DynamicVariables=1

Disabled=1

[MeasureDay2Glyph]
Measure=String
String=[MeasureDay2Code]
RegExpSubstitute=1
Substitute="^45$":"🌫","^3$":"☁","^85$":"🌨","^66$":"🌧","^48$":"🌫","^80$":"🌧","^55$":"🌧","^65$":"🌧","^99$":"⛈","^61$":"🌧","^56$":"🌧","^0$":"☀","^96$":"⛈","^75$":"🌨","^57$":"🌧","^71$":"🌨","^53$":"🌧","^95$":"⛈","^63$":"🌧","^82$":"🌧","^77$":"🌨","^81$":"🌧","^73$":"🌨","^51$":"🌧","^2$":"⛅","^1$":"⛅","^86$":"🌨","^67$":"🌧"
Group=WeatherHelpers
UpdateDivider=-1
DynamicVariables=1

Disabled=1

[MeasureDay3Glyph]
Measure=String
String=[MeasureDay3Code]
RegExpSubstitute=1
Substitute="^45$":"🌫","^3$":"☁","^85$":"🌨","^66$":"🌧","^48$":"🌫","^80$":"🌧","^55$":"🌧","^65$":"🌧","^99$":"⛈","^61$":"🌧","^56$":"🌧","^0$":"☀","^96$":"⛈","^75$":"🌨","^57$":"🌧","^71$":"🌨","^53$":"🌧","^95$":"⛈","^63$":"🌧","^82$":"🌧","^77$":"🌨","^81$":"🌧","^73$":"🌨","^51$":"🌧","^2$":"⛅","^1$":"⛅","^86$":"🌨","^67$":"🌧"
Group=WeatherHelpers
UpdateDivider=-1
DynamicVariables=1

Disabled=1

[MeasureDay4Glyph]
Measure=String
String=[MeasureDay4Code]
RegExpSubstitute=1
Substitute="^45$":"🌫","^3$":"☁","^85$":"🌨","^66$":"🌧","^48$":"🌫","^80$":"🌧","^55$":"🌧","^65$":"🌧","^99$":"⛈","^61$":"🌧","^56$":"🌧","^0$":"☀","^96$":"⛈","^75$":"🌨","^57$":"🌧","^71$":"🌨","^53$":"🌧","^95$":"⛈","^63$":"🌧","^82$":"🌧","^77$":"🌨","^81$":"🌧","^73$":"🌨","^51$":"🌧","^2$":"⛅","^1$":"⛅","^86$":"🌨","^67$":"🌧"
Group=WeatherHelpers
UpdateDivider=-1
DynamicVariables=1

Disabled=1

[MeasureDay5Glyph]
Measure=String
String=[MeasureDay5Code]
RegExpSubstitute=1
Substitute="^45$":"🌫","^3$":"☁","^85$":"🌨","^66$":"🌧","^48$":"🌫","^80$":"🌧","^55$":"🌧","^65$":"🌧","^99$":"⛈","^61$":"🌧","^56$":"🌧","^0$":"☀","^96$":"⛈","^75$":"🌨","^57$":"🌧","^71$":"🌨","^53$":"🌧","^95$":"⛈","^63$":"🌧","^82$":"🌧","^77$":"🌨","^81$":"🌧","^73$":"🌨","^51$":"🌧","^2$":"⛅","^1$":"⛅","^86$":"🌨","^67$":"🌧"
Group=WeatherHelpers
UpdateDivider=-1
DynamicVariables=1

Disabled=1

[MeasureDay1Name]
Measure=Time
TimeStamp=[MeasureDay1DateRaw]
TimeStampFormat=%Y-%m-%d
Format=%a
Group=WeatherHelpers
UpdateDivider=-1
DynamicVariables=1

Disabled=1

[MeasureDay2Name]
Measure=Time
TimeStamp=[MeasureDay2DateRaw]
TimeStampFormat=%Y-%m-%d
Format=%a
Group=WeatherHelpers
UpdateDivider=-1
DynamicVariables=1

Disabled=1

[MeasureDay3Name]
Measure=Time
TimeStamp=[MeasureDay3DateRaw]
TimeStampFormat=%Y-%m-%d
Format=%a
Group=WeatherHelpers
UpdateDivider=-1
DynamicVariables=1

Disabled=1

[MeasureDay4Name]
Measure=Time
TimeStamp=[MeasureDay4DateRaw]
TimeStampFormat=%Y-%m-%d
Format=%a
Group=WeatherHelpers
UpdateDivider=-1
DynamicVariables=1

Disabled=1

[MeasureDay5Name]
Measure=Time
TimeStamp=[MeasureDay5DateRaw]
TimeStampFormat=%Y-%m-%d
Format=%a
Group=WeatherHelpers
UpdateDivider=-1
DynamicVariables=1

Disabled=1

