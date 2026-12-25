from __future__ import annotations

import json
from pathlib import Path
import sys
import unittest

REPO_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO_ROOT / "tool"))

import geo_regions as gr  # noqa: E402


class GeoRegionsTest(unittest.TestCase):
    def test_japan_prefectures_completeness_and_resolution(self) -> None:
        jp_codes = [c for c in gr.BY_CODE if c.startswith("JP-")]
        self.assertEqual(len(jp_codes), 47)

        # Kyoto / Uji
        self.assertEqual(gr.resolve_region(34.8893, 135.8077), "JP-26")
        self.assertEqual(gr.resolve_region(35.0, 135.75, "宇治市"), "JP-26")
        # Tokyo / Tama
        self.assertEqual(gr.resolve_region(35.6873, 139.7232), "JP-13")
        self.assertEqual(gr.resolve_region(35.6499, 139.4481, "多摩市"), "JP-13")
        # Kanagawa / Kamakura
        self.assertEqual(gr.resolve_region(35.3361, 139.5467, "镰仓市"), "JP-14")
        # Hokkaido & Okinawa
        self.assertEqual(gr.resolve_region(43.06, 141.35), "JP-01")
        self.assertEqual(gr.resolve_region(26.21, 127.68), "JP-47")

        kyoto = gr.region_metadata("JP-26")
        self.assertEqual(kyoto["zhHant"], "京都府")
        self.assertEqual(kyoto["area"], "Kansai")

    def test_overseas_and_invalid_coordinates(self) -> None:
        self.assertEqual(gr.resolve_region(25.0330, 121.5654), "TW")
        self.assertEqual(gr.resolve_region(51.5074, -0.1278), "GB")
        self.assertEqual(gr.resolve_region(48.8566, 2.3522), "FR")
        # Open Pacific Ocean returns None
        self.assertIsNone(gr.resolve_region(10.0, 160.0))
        # Placeholder [0, 0] or NaN returns None
        self.assertIsNone(gr.resolve_region(0.0, 0.0))
        self.assertIsNone(gr.resolve_region(float("nan"), 135.0))

    def test_repo_catalog_overrides_file_valid(self) -> None:
        path = REPO_ROOT / "data" / "catalog_overrides.json"
        self.assertTrue(path.exists())
        data = json.loads(path.read_text(encoding="utf-8"))
        self.assertEqual(data["schema"], 1)
        self.assertIsInstance(data["workAliases"], dict)
        self.assertIsInstance(data["spotOverrides"], dict)
        self.assertIn("115908", data["workAliases"])


if __name__ == "__main__":
    unittest.main()
