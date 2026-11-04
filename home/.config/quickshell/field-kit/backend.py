#!/usr/bin/env python3
"""Safe weather and wallpaper backend for the field-kit quickshell panel.

Weather location comes from the environment (no location is baked in):
  FIELDKIT_LAT, FIELDKIT_LON   decimal degrees (default 0, 0 -- set yours!)
  FIELDKIT_TZ                  e.g. Europe/Oslo (default "auto")
  FIELDKIT_PLACE               label shown in the panel
  FIELDKIT_UNITS               "metric" or "imperial" (default metric)
"""

import argparse
import json
import os
import subprocess
import sys
import time
from datetime import date
from pathlib import Path
from urllib.parse import urlencode
from urllib.request import urlopen


WALLPAPER_EXTENSIONS = {
    ".bmp",
    ".gif",
    ".jpeg",
    ".jpg",
    ".png",
    ".tiff",
    ".webp",
}

WEATHER_DESCRIPTIONS = {
    0: "Clear",
    1: "Mainly Clear",
    2: "Partly Cloudy",
    3: "Overcast",
    45: "Foggy",
    48: "Rime Fog",
    51: "Light Drizzle",
    53: "Drizzle",
    55: "Heavy Drizzle",
    61: "Light Rain",
    63: "Rain",
    65: "Heavy Rain",
    71: "Light Snow",
    73: "Snow",
    75: "Heavy Snow",
    77: "Snow Grains",
    80: "Rain Showers",
    81: "Rain Showers",
    82: "Heavy Rain Showers",
    85: "Snow Showers",
    86: "Heavy Snow Showers",
    95: "Thunderstorm",
    96: "Thunderstorm with Hail",
    99: "Severe Thunderstorm",
}

HOME = Path.home()
WALLPAPER_LIBRARY = HOME / "Pictures" / "wallpapers"
WEATHER_CACHE = HOME / ".cache" / "field-kit" / "forecast.json"
WEATHER_CACHE_SECONDS = 900
IMPERIAL = os.environ.get("FIELDKIT_UNITS", "metric") == "imperial"
PLACE = os.environ.get("FIELDKIT_PLACE", "Forecast")
WEATHER_QUERY = {
    "latitude": os.environ.get("FIELDKIT_LAT", "0"),
    "longitude": os.environ.get("FIELDKIT_LON", "0"),
    "current": "temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m",
    "daily": "weather_code,temperature_2m_max,temperature_2m_min",
    "temperature_unit": "fahrenheit" if IMPERIAL else "celsius",
    "wind_speed_unit": "mph" if IMPERIAL else "kmh",
    "timezone": os.environ.get("FIELDKIT_TZ", "auto"),
    "forecast_days": "5",
}


def validate_wallpaper(candidate: str | Path, library: str | Path) -> Path:
    """Resolve a wallpaper path and keep it inside the configured library."""
    library_path = Path(library).expanduser().resolve(strict=True)
    candidate_path = Path(candidate).expanduser().resolve(strict=True)
    if not candidate_path.is_relative_to(library_path):
        raise ValueError("wallpaper is outside wallpaper library")
    if not candidate_path.is_file() or candidate_path.suffix.lower() not in WALLPAPER_EXTENSIONS:
        raise ValueError("unsupported wallpaper type")
    return candidate_path


def list_wallpapers(library: str | Path) -> list[dict[str, str]]:
    """Return recursive static-image entries without following symlinks."""
    library_path = Path(library).expanduser().resolve(strict=True)
    entries = []
    for candidate in sorted(library_path.rglob("*"), key=lambda path: str(path).casefold()):
        if candidate.is_symlink() or candidate.suffix.lower() not in WALLPAPER_EXTENSIONS:
            continue
        try:
            path = validate_wallpaper(candidate, library_path)
        except (FileNotFoundError, ValueError):
            continue
        entries.append({"name": path.stem, "path": str(path), "uri": path.as_uri()})
    return entries


def wallpaper_apply_command(path: Path, monitor: str) -> list[str]:
    return [
        "awww",
        "img",
        "-o",
        monitor,
        str(path),
        "--transition-fps",
        "60",
        "--transition-type",
        "any",
        "--transition-duration",
        "2",
        "--transition-bezier",
        ".43,1.19,1,.4",
    ]


def weather_description(code: int) -> str:
    return WEATHER_DESCRIPTIONS.get(code, "Unknown")


def normalize_forecast(payload: dict[str, object]) -> dict[str, object]:
    """Reduce Open-Meteo's response to the fields the panel renders."""
    current = payload["current"]
    daily = payload["daily"]
    current_code = int(current["weather_code"])
    days = []
    for day, high, low, code in zip(
        daily["time"],
        daily["temperature_2m_max"],
        daily["temperature_2m_min"],
        daily["weather_code"],
        strict=True,
    ):
        weather_code = int(code)
        days.append(
            {
                "date": day,
                "weekday": date.fromisoformat(day).strftime("%a"),
                "high": round(float(high)),
                "low": round(float(low)),
                "code": weather_code,
                "description": weather_description(weather_code),
            }
        )
    return {
        "current": {
            "temperature": round(float(current["temperature_2m"])),
            "apparent": round(float(current["apparent_temperature"])),
            "humidity": round(float(current["relative_humidity_2m"])),
            "wind": round(float(current["wind_speed_10m"])),
            "code": current_code,
            "description": weather_description(current_code),
        },
        "daily": days,
    }


def fetch_forecast() -> dict[str, object]:
    """Fetch Open-Meteo data, retaining a small last-known-good cache."""
    cached = None
    if WEATHER_CACHE.is_file():
        try:
            cached = json.loads(WEATHER_CACHE.read_text(encoding="utf-8"))
            if time.time() - WEATHER_CACHE.stat().st_mtime < WEATHER_CACHE_SECONDS:
                return cached
        except (OSError, ValueError):
            cached = None

    url = "https://api.open-meteo.com/v1/forecast?" + urlencode(WEATHER_QUERY)
    try:
        with urlopen(url, timeout=8) as response:
            result = normalize_forecast(json.load(response))
        result["location"] = PLACE
        result["units"] = {"t": "°F" if IMPERIAL else "°C", "w": "mph" if IMPERIAL else "km/h"}
        result["stale"] = False
        WEATHER_CACHE.parent.mkdir(parents=True, exist_ok=True)
        temporary = WEATHER_CACHE.with_suffix(".tmp")
        temporary.write_text(json.dumps(result), encoding="utf-8")
        os.replace(temporary, WEATHER_CACHE)
        return result
    except Exception:
        if cached is not None:
            cached["stale"] = True
            return cached
        raise


def current_wallpaper(library: Path) -> str:
    current = HOME / ".config" / "rofi" / ".current_wallpaper"
    try:
        return str(validate_wallpaper(current, library))
    except (FileNotFoundError, ValueError):
        return ""


def focused_monitor() -> str:
    result = subprocess.run(
        ["hyprctl", "monitors", "-j"],
        check=True,
        capture_output=True,
        text=True,
    )
    monitors = json.loads(result.stdout)
    for monitor in monitors:
        if monitor.get("focused"):
            return str(monitor["name"])
    if monitors:
        return str(monitors[0]["name"])
    raise RuntimeError("no Hyprland monitor found")


def apply_wallpaper(candidate: str) -> Path:
    """Apply one validated static wallpaper using the existing awww/Wallust flow."""
    path = validate_wallpaper(candidate, WALLPAPER_LIBRARY)
    monitor = focused_monitor()

    for process in ("mpvpaper", "swaybg", "hyprpaper"):
        subprocess.run(["pkill", process], check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    daemon = subprocess.run(
        ["pgrep", "-x", "awww-daemon"],
        check=False,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    if daemon.returncode != 0:
        subprocess.Popen(
            ["awww-daemon", "--format", "xrgb"],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            start_new_session=True,
        )
        time.sleep(0.4)

    subprocess.run(wallpaper_apply_command(path, monitor), check=True)
    subprocess.run([str(HOME / ".config" / "hypr" / "scripts" / "WallustSwww.sh")], check=True)
    subprocess.run([str(HOME / ".config" / "hypr" / "scripts" / "Refresh.sh")], check=True)
    return path


def print_json(payload: dict[str, object]) -> None:
    print(json.dumps(payload, ensure_ascii=False))


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("weather")
    commands.add_parser("wallpapers")
    apply_parser = commands.add_parser("apply-wallpaper")
    apply_parser.add_argument("path")
    args = parser.parse_args(argv)

    try:
        if args.command == "weather":
            print_json({"ok": True, **fetch_forecast()})
        elif args.command == "wallpapers":
            print_json(
                {
                    "ok": True,
                    "root": str(WALLPAPER_LIBRARY),
                    "current": current_wallpaper(WALLPAPER_LIBRARY),
                    "items": list_wallpapers(WALLPAPER_LIBRARY),
                }
            )
        else:
            path = apply_wallpaper(args.path)
            print_json({"ok": True, "path": str(path)})
        return 0
    except Exception as error:
        print_json({"ok": False, "error": str(error)})
        return 1


if __name__ == "__main__":
    sys.exit(main())
