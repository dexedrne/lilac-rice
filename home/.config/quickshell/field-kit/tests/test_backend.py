#!/usr/bin/env python3
"""Focused checks for the field-kit data boundary."""

import sys
import tempfile
import unittest
from pathlib import Path


COMPANION_DIR = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(COMPANION_DIR))

import backend  # noqa: E402


class WallpaperValidationTests(unittest.TestCase):
    def test_validate_wallpaper_rejects_existing_file_outside_library(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            base = Path(temp_dir)
            library = base / "wallpapers"
            library.mkdir()
            outside = base / "secret.png"
            outside.write_bytes(b"not really an image")

            with self.assertRaisesRegex(ValueError, "outside wallpaper library"):
                backend.validate_wallpaper(outside, library)

    def test_validate_wallpaper_rejects_non_media_file_inside_library(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            library = Path(temp_dir)
            note = library / "notes.txt"
            note.write_text("not a wallpaper", encoding="utf-8")

            with self.assertRaisesRegex(ValueError, "unsupported wallpaper type"):
                backend.validate_wallpaper(note, library)

    def test_validate_wallpaper_rejects_video_in_static_gallery(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            library = Path(temp_dir)
            video = library / "loop.webm"
            video.write_bytes(b"not really a video")

            with self.assertRaisesRegex(ValueError, "unsupported wallpaper type"):
                backend.validate_wallpaper(video, library)

    def test_list_wallpapers_is_recursive_sorted_and_excludes_escaping_symlink(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            base = Path(temp_dir)
            library = base / "wallpapers"
            nested = library / "nested"
            nested.mkdir(parents=True)
            first = nested / "A knight's rest.png"
            second = library / "zeta.jpg"
            ignored = library / "notes.txt"
            outside = base / "outside.png"
            first.write_bytes(b"image")
            second.write_bytes(b"image")
            ignored.write_text("ignore", encoding="utf-8")
            outside.write_bytes(b"image")
            (library / "escape.png").symlink_to(outside)

            self.assertEqual(
                backend.list_wallpapers(library),
                [
                    {"name": "A knight's rest", "path": str(first), "uri": first.as_uri()},
                    {"name": "zeta", "path": str(second), "uri": second.as_uri()},
                ],
            )

    def test_wallpaper_apply_command_keeps_path_in_one_argv_element(self):
        path = Path("/tmp/keep'; notify-send nope; #.png")

        self.assertEqual(
            backend.wallpaper_apply_command(path, "eDP-1"),
            [
                "awww",
                "img",
                "-o",
                "eDP-1",
                str(path),
                "--transition-fps",
                "60",
                "--transition-type",
                "any",
                "--transition-duration",
                "2",
                "--transition-bezier",
                ".43,1.19,1,.4",
            ],
        )


class ForecastTests(unittest.TestCase):
    def test_normalize_forecast_pairs_each_day_with_its_high_low_and_code(self):
        api_payload = {
            "current": {
                "temperature_2m": 72.6,
                "apparent_temperature": 70.8,
                "relative_humidity_2m": 58,
                "weather_code": 2,
                "wind_speed_10m": 6.4,
            },
            "daily": {
                "time": ["2026-08-29", "2026-08-30"],
                "temperature_2m_max": [81.2, 77.7],
                "temperature_2m_min": [66.4, 63.1],
                "weather_code": [1, 61],
            },
        }

        result = backend.normalize_forecast(api_payload)

        self.assertEqual(
            result["current"],
            {
                "temperature": 73,
                "apparent": 71,
                "humidity": 58,
                "wind": 6,
                "code": 2,
                "description": "Partly Cloudy",
            },
        )
        self.assertEqual(
            result["daily"],
            [
                {
                    "date": "2026-08-29",
                    "weekday": "Sat",
                    "high": 81,
                    "low": 66,
                    "code": 1,
                    "description": "Mainly Clear",
                },
                {
                    "date": "2026-08-30",
                    "weekday": "Sun",
                    "high": 78,
                    "low": 63,
                    "code": 61,
                    "description": "Light Rain",
                },
            ],
        )


if __name__ == "__main__":
    unittest.main()
