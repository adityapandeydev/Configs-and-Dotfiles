pragma Singleton
import QtQuick
import Quickshell
import qs.common

// Weather from open-meteo.com (no account needed). Only the place name is sent.
Singleton {
    id: root
    readonly property string place: Settings.weatherPlace
    property var spot: null
    property var now: null
    property var days: []
    readonly property bool ready: now !== null
    readonly property string temperature: ready ? Math.round(now.temperature_2m) + "°" : ""
    readonly property string icon: ready ? iconFor(now.weather_code, now.is_day) : "cloud"
    readonly property string words: ready ? wordsFor(now.weather_code) : ""

    onPlaceChanged: { spot = null; now = null; days = []; load() }
    Component.onCompleted: load()
    Timer { interval: root.ready ? 900000 : 8000; repeat: true; running: root.place !== ""; onTriggered: root.load() }

    function get(url, done) {
        const r = new XMLHttpRequest()
        r.onreadystatechange = () => {
            if (r.readyState !== XMLHttpRequest.DONE || r.status !== 200) return
            try { done(JSON.parse(r.responseText)) } catch (e) { console.warn("weather:", e) }
        }
        r.open("GET", url); r.send()
    }
    function load() {
        if (!place) return
        if (spot) return forecast()
        const asked = place
        get("https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + encodeURIComponent(asked), d => {
            if (asked !== root.place || !d.results?.length) return
            root.spot = d.results[0]; root.forecast()
        })
    }
    function forecast() {
        const asked = place
        get(`https://api.open-meteo.com/v1/forecast?latitude=${spot.latitude}&longitude=${spot.longitude}&current=temperature_2m,weather_code,is_day,relative_humidity_2m,apparent_temperature&hourly=temperature_2m,weather_code,is_day&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,precipitation_probability_max,wind_speed_10m_max,uv_index_max&forecast_days=7&timezone=auto`, d => {
            if (asked !== root.place) return
            root.now = d.current
            root.days = d.daily.time.map((t, i) => ({ date: t, code: d.daily.weather_code[i], high: Math.round(d.daily.temperature_2m_max[i]), low: Math.round(d.daily.temperature_2m_min[i]),
                rise: d.daily.sunrise[i], set: d.daily.sunset[i], rain: d.daily.precipitation_probability_max[i] ?? 0, wind: d.daily.wind_speed_10m_max[i] ?? 0, uv: d.daily.uv_index_max[i] ?? 0,
                hours: d.hourly.time.map((h, j) => ({ h: h, temp: Math.round(d.hourly.temperature_2m[j]), code: d.hourly.weather_code[j], light: d.hourly.is_day[j] })).filter(x => x.h.startsWith(t)) }))
        })
    }
    function iconFor(c, day) {
        if (c <= 1) return day ? "sun" : "moon"
        if (c <= 3) return "cloud"
        if (c <= 48) return "fog"
        if (c <= 67 || (c >= 80 && c <= 82)) return "rain"
        if (c <= 86) return "snow"
        return "storm"
    }
    function wordsFor(c) {
        if (c === 0) return "Clear"
        if (c === 1) return "Mostly clear"
        if (c === 2) return "Partly cloudy"
        if (c === 3) return "Cloudy"
        if (c <= 48) return "Fog"
        if (c <= 57) return "Drizzle"
        if (c <= 67) return "Rain"
        if (c <= 77) return "Snow"
        if (c <= 82) return "Showers"
        if (c <= 86) return "Snow showers"
        return "Thunderstorm"
    }
}
