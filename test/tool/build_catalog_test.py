from __future__ import annotations

import hashlib
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
from pathlib import Path
import sys
import tempfile
import threading
import unittest

REPO_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO_ROOT / "tool"))

import build_catalog as bc  # noqa: E402


def _make_sample_dataset(version: str = "v100") -> tuple[bytes, bytes, bytes]:
    # Compact Anitabi g.json format: [works, pageSize, version]
    # Work: [0]=id, [1]=cn, [3]=jp, [12]=[spotId, lat, lng, prio, ...]
    works = [
        [
            115908,
            "吹响！上低音号",
            "",
            "響け！ユーフォニアム",
            "",
            "",
            "",
            0,
            0,
            0,
            0,
            0,
            [
                "s1", 34.8893, 135.8077, 1,  # Kyoto 34_135
                "s2", 34.8920, 135.8110, 2,  # Kyoto 34_135
                "zero", 0, 0, 0,             # [0,0] ignored
                "oob", 95.0, 135.0, 0,       # out of bounds ignored
            ],
        ],
        [
            120001,
            "你的名字。",
            "",
            "君の名は。",
            "",
            "",
            "",
            0,
            0,
            0,
            0,
            0,
            [
                "t1", 35.6873, 139.7232, 1,  # Tokyo 35_139
            ],
        ],
        [
            900001,
            "",
            "",
            "Andes Pilgrim",
            "",
            "",
            "",
            0,
            0,
            0,
            0,
            0,
            [
                "a1", -33.8688, -70.6693, 3,  # Negative coords -> -34_-71
            ],
        ],
    ]
    g_bytes = json.dumps([works, 2, version], ensure_ascii=False).encode("utf-8")
    g0_bytes = json.dumps(
        [
            [115908, [], [["s1", "平等院表参道"]]],
            [120001, [], [["t1", "須賀神社階段"]]],
        ],
        ensure_ascii=False,
    ).encode("utf-8")
    g1_bytes = json.dumps(
        [
            [900001, [], [["a1", "Santiago View"]]],
        ],
        ensure_ascii=False,
    ).encode("utf-8")
    return g_bytes, g0_bytes, g1_bytes


class BuildCatalogTest(unittest.TestCase):
    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.root = Path(self._tmp.name)

    def tearDown(self) -> None:
        self._tmp.cleanup()

    def test_end_to_end_local_build_and_spatial_shards(self) -> None:
        in_dir = self.root / "input"
        out_dir = self.root / "site"
        in_dir.mkdir()

        g_bytes, g0_bytes, g1_bytes = _make_sample_dataset()
        (in_dir / "g.json").write_bytes(g_bytes)
        (in_dir / "g0.json").write_bytes(g0_bytes)
        (in_dir / "g1.json").write_bytes(g1_bytes)

        gh_out = self.root / "github_output.txt"
        summary = bc.build_catalog(
            output_dir=out_dir,
            input_dir=in_dir,
            min_works=3,
            min_spots=4,
            github_output=gh_out,
        )

        self.assertTrue(summary["changed"])
        self.assertEqual(summary["workCount"], 3)
        self.assertEqual(summary["spotCount"], 4)
        self.assertEqual(summary["cellCount"], 3)

        # Verify manifest checksums and site files
        manifest = json.loads(
            (out_dir / "catalog" / "manifest.json").read_text(encoding="utf-8")
        )
        self.assertEqual(manifest["schemaVersion"], 1)
        self.assertEqual(manifest["license"], "CC BY-NC-SA 4.0")
        self.assertEqual(manifest["pageCount"], 2)
        for rel, meta in manifest["files"].items():
            raw = (out_dir / "catalog" / rel).read_bytes()
            self.assertEqual(len(raw), meta["bytes"])
            self.assertEqual(hashlib.sha256(raw).hexdigest(), meta["sha256"])

        self.assertTrue((out_dir / ".nojekyll").exists())
        self.assertTrue((out_dir / "index.html").exists())
        self.assertTrue((out_dir / "catalog" / "NOTICE.md").exists())

        # Verify grid_index & negative coordinate cell sharding
        grid = json.loads(
            (out_dir / "catalog" / "spatial" / "grid_index.json").read_text(
                encoding="utf-8"
            )
        )
        self.assertEqual(grid["schema"], 1)
        self.assertEqual(grid["cellSizeDeg"], 1)
        self.assertEqual(
            sorted(grid["cells"].keys()),
            ["-34_-71", "34_135", "35_139"],
        )

        for cid, cmeta in grid["cells"].items():
            cell_path = out_dir / "catalog" / "spatial" / "cells" / f"{cid}.json"
            raw = cell_path.read_bytes()
            self.assertEqual(len(raw), cmeta["b"])
            self.assertEqual(hashlib.sha256(raw).hexdigest(), cmeta["sha256"])

        kyoto = json.loads(
            (out_dir / "catalog" / "spatial" / "cells" / "34_135.json").read_text(
                encoding="utf-8"
            )
        )
        self.assertEqual(kyoto["works"]["115908"]["t"], "響け！ユーフォニアム")
        self.assertEqual(kyoto["works"]["115908"]["cn"], "吹响！上低音号")
        self.assertEqual(kyoto["works"]["115908"]["n"], 2)
        self.assertEqual(len(kyoto["spots"]), 2)

        andes = json.loads(
            (out_dir / "catalog" / "spatial" / "cells" / "-34_-71.json").read_text(
                encoding="utf-8"
            )
        )
        self.assertNotIn("cn", andes["works"]["900001"])

        gh_text = gh_out.read_text(encoding="utf-8")
        self.assertIn("changed=true\n", gh_text)
        self.assertIn("cell_count=3\n", gh_text)

    def test_unchanged_version_skips_unless_forced(self) -> None:
        in_dir = self.root / "input"
        out_dir = self.root / "site"
        in_dir.mkdir()
        g_bytes, g0_bytes, g1_bytes = _make_sample_dataset(version="v100")
        (in_dir / "g.json").write_bytes(g_bytes)
        (in_dir / "g0.json").write_bytes(g0_bytes)
        (in_dir / "g1.json").write_bytes(g1_bytes)

        bc.build_catalog(
            output_dir=out_dir,
            input_dir=in_dir,
            min_works=3,
            min_spots=4,
        )
        manifest_path = out_dir / "catalog" / "manifest.json"
        first_gen = json.loads(manifest_path.read_text(encoding="utf-8"))["generatedAt"]

        gh_skip = self.root / "skip.out"
        skipped = bc.build_catalog(
            output_dir=out_dir,
            input_dir=in_dir,
            previous_manifest_ref=str(manifest_path),
            min_works=3,
            min_spots=4,
            github_output=gh_skip,
        )
        self.assertFalse(skipped["changed"])
        self.assertIn("changed=false\n", gh_skip.read_text(encoding="utf-8"))
        self.assertEqual(
            json.loads(manifest_path.read_text(encoding="utf-8"))["generatedAt"],
            first_gen,
        )

        forced = bc.build_catalog(
            output_dir=out_dir,
            input_dir=in_dir,
            previous_manifest_ref=str(manifest_path),
            min_works=3,
            min_spots=4,
            force=True,
        )
        self.assertTrue(forced["changed"])

    def test_regression_guard_rejects_large_drop_and_preserves_existing_site(self) -> None:
        in_dir = self.root / "input"
        out_dir = self.root / "site"
        in_dir.mkdir()
        sentinel = out_dir / "catalog" / "manifest.json"
        sentinel.parent.mkdir(parents=True)
        prev_manifest = {
            "schemaVersion": 1,
            "datasetVersion": "v99",
            "workCount": 100,
            "spotCount": 1000,
            "cellCount": 10,
        }
        sentinel.write_text(json.dumps(prev_manifest), encoding="utf-8")

        g_bytes, g0_bytes, g1_bytes = _make_sample_dataset(version="v100")
        (in_dir / "g.json").write_bytes(g_bytes)
        (in_dir / "g0.json").write_bytes(g0_bytes)
        (in_dir / "g1.json").write_bytes(g1_bytes)

        with self.assertRaises(bc.CatalogValidationError):
            bc.build_catalog(
                output_dir=out_dir,
                input_dir=in_dir,
                previous_manifest_ref=str(sentinel),
                min_works=1,
                min_spots=1,
                max_drop_ratio=0.15,
            )

        # Existing output remains untouched
        preserved = json.loads(sentinel.read_text(encoding="utf-8"))
        self.assertEqual(preserved["datasetVersion"], "v99")

    def test_corrupt_detail_page_fails_without_writing_output(self) -> None:
        in_dir = self.root / "input"
        out_dir = self.root / "site"
        in_dir.mkdir()
        g_bytes, g0_bytes, _ = _make_sample_dataset()
        (in_dir / "g.json").write_bytes(g_bytes)
        (in_dir / "g0.json").write_bytes(g0_bytes)
        (in_dir / "g1.json").write_text("<html>not json</html>", encoding="utf-8")

        with self.assertRaises(bc.CatalogValidationError):
            bc.build_catalog(
                output_dir=out_dir,
                input_dir=in_dir,
                min_works=3,
                min_spots=4,
            )
        self.assertFalse(out_dir.exists())

    def test_http_mirror_fallback_skips_403_and_html_hosts(self) -> None:
        g_bytes, g0_bytes, g1_bytes = _make_sample_dataset()
        hits: list[str] = []

        class _Handler(BaseHTTPRequestHandler):
            def log_message(self, format: str, *args: object) -> None:  # noqa: A002
                return

            def do_GET(self) -> None:  # noqa: N802
                hits.append(self.path)
                if self.path.startswith("/h1/"):
                    self.send_response(403)
                    self.end_headers()
                    return
                if self.path.startswith("/h2/"):
                    self.send_response(200)
                    self.end_headers()
                    self.wfile.write(b"<!doctype html><html>blocked</html>")
                    return
                if self.path == "/h3/g.json":
                    self.send_response(200)
                    self.end_headers()
                    self.wfile.write(g_bytes)
                    return
                if self.path == "/h3/g0.json":
                    self.send_response(200)
                    self.end_headers()
                    self.wfile.write(g0_bytes)
                    return
                if self.path == "/h3/g1.json":
                    self.send_response(200)
                    self.end_headers()
                    self.wfile.write(g1_bytes)
                    return
                self.send_response(404)
                self.end_headers()

        server = ThreadingHTTPServer(("127.0.0.1", 0), _Handler)
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        try:
            port = server.server_address[1]
            out_dir = self.root / "http_site"
            summary = bc.build_catalog(
                output_dir=out_dir,
                base_urls=[
                    f"http://127.0.0.1:{port}/h1",
                    f"http://127.0.0.1:{port}/h2",
                    f"http://127.0.0.1:{port}/h3",
                ],
                min_works=3,
                min_spots=4,
                request_delay=0.0,
            )
            self.assertEqual(summary["workCount"], 3)
            # h1 returned 403 on g.json so it must never be queried again for g0/g1
            h1_hits = [p for p in hits if p.startswith("/h1/")]
            self.assertEqual(h1_hits, ["/h1/g.json"])
            # Subsequent pages went straight to /h3
            h3_hits = [p for p in hits if p.startswith("/h3/")]
            self.assertEqual(h3_hits, ["/h3/g.json", "/h3/g0.json", "/h3/g1.json"])
        finally:
            server.shutdown()
            server.server_close()

    def test_single_host_retry_prevents_mixed_snapshot(self) -> None:
        stale_g, stale_g0, _ = _make_sample_dataset(version="v-stale")
        good_g, good_g0, good_g1 = _make_sample_dataset(version="v-good")

        class _Handler(BaseHTTPRequestHandler):
            def log_message(self, format: str, *args: object) -> None:  # noqa: A002
                return

            def do_GET(self) -> None:  # noqa: N802
                if self.path == "/h1/g.json":
                    self.send_response(200)
                    self.end_headers()
                    self.wfile.write(stale_g)
                    return
                if self.path == "/h1/g0.json":
                    self.send_response(200)
                    self.end_headers()
                    self.wfile.write(stale_g0)
                    return
                if self.path == "/h1/g1.json":
                    self.send_response(500)
                    self.end_headers()
                    return
                if self.path == "/h2/g.json":
                    self.send_response(200)
                    self.end_headers()
                    self.wfile.write(good_g)
                    return
                if self.path == "/h2/g0.json":
                    self.send_response(200)
                    self.end_headers()
                    self.wfile.write(good_g0)
                    return
                if self.path == "/h2/g1.json":
                    self.send_response(200)
                    self.end_headers()
                    self.wfile.write(good_g1)
                    return
                self.send_response(404)
                self.end_headers()

        server = ThreadingHTTPServer(("127.0.0.1", 0), _Handler)
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        try:
            port = server.server_address[1]
            out_dir = self.root / "consistent_site"
            summary = bc.build_catalog(
                output_dir=out_dir,
                base_urls=[
                    f"http://127.0.0.1:{port}/h1",
                    f"http://127.0.0.1:{port}/h2",
                ],
                min_works=3,
                min_spots=4,
                request_delay=0.0,
            )
            self.assertEqual(summary["datasetVersion"], "v-good")
            self.assertTrue(summary["upstreamHost"].endswith("/h2"))
            on_disk_g = json.loads(
                (out_dir / "catalog" / "d" / "g.json").read_text(encoding="utf-8")
            )
            self.assertEqual(on_disk_g[2], "v-good")
        finally:
            server.shutdown()
            server.server_close()

    def test_cross_page_work_mismatch_rejected(self) -> None:
        in_dir = self.root / "input_mismatch"
        out_dir = self.root / "site_mismatch"
        in_dir.mkdir()
        g_bytes, _, _ = _make_sample_dataset()
        wrong_page = json.dumps([[888888, [], [["x", "Unrelated"]]]]).encode("utf-8")
        (in_dir / "g.json").write_bytes(g_bytes)
        (in_dir / "g0.json").write_bytes(wrong_page)
        (in_dir / "g1.json").write_bytes(wrong_page)

        with self.assertRaises(bc.CatalogValidationError):
            bc.build_catalog(
                output_dir=out_dir,
                input_dir=in_dir,
                min_works=3,
                min_spots=4,
            )
        self.assertFalse(out_dir.exists())

    def test_three_mirror_fallback_reaches_third_host_after_partial_second_host_failure(self) -> None:
        g_bytes, g0_bytes, g1_bytes = _make_sample_dataset(version="v-third")
        hits: list[str] = []

        class _Handler(BaseHTTPRequestHandler):
            def log_message(self, format: str, *args: object) -> None:  # noqa: A002
                return

            def do_GET(self) -> None:  # noqa: N802
                hits.append(self.path)
                if self.path == "/h1/g.json":
                    self.send_response(500)
                    self.end_headers()
                    return
                if self.path == "/h2/g.json":
                    self.send_response(200)
                    self.end_headers()
                    self.wfile.write(g_bytes)
                    return
                if self.path == "/h2/g0.json":
                    self.send_response(500)
                    self.end_headers()
                    return
                if self.path == "/h3/g.json":
                    self.send_response(200)
                    self.end_headers()
                    self.wfile.write(g_bytes)
                    return
                if self.path == "/h3/g0.json":
                    self.send_response(200)
                    self.end_headers()
                    self.wfile.write(g0_bytes)
                    return
                if self.path == "/h3/g1.json":
                    self.send_response(200)
                    self.end_headers()
                    self.wfile.write(g1_bytes)
                    return
                self.send_response(404)
                self.end_headers()

        server = ThreadingHTTPServer(("127.0.0.1", 0), _Handler)
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        try:
            port = server.server_address[1]
            out_dir = self.root / "third_mirror_site"
            summary = bc.build_catalog(
                output_dir=out_dir,
                base_urls=[
                    f"http://127.0.0.1:{port}/h1",
                    f"http://127.0.0.1:{port}/h2",
                    f"http://127.0.0.1:{port}/h3",
                ],
                min_works=3,
                min_spots=4,
                request_delay=0.0,
            )
            self.assertEqual(summary["datasetVersion"], "v-third")
            self.assertTrue(summary["upstreamHost"].endswith("/h3"))
            self.assertEqual(hits.count("/h1/g.json"), 1)
            notice = (out_dir / "catalog" / "NOTICE.md").read_text(encoding="utf-8")
            self.assertIn("spatial/", notice)
            self.assertIn("CC BY-NC-SA 4.0", notice)
        finally:
            server.shutdown()
            server.server_close()

    def test_load_previous_manifest_raises_catalog_validation_error_on_bad_input(self) -> None:
        bad_json = self.root / "bad.json"
        bad_json.write_text("{broken", encoding="utf-8")
        with self.assertRaises(bc.CatalogValidationError):
            bc.load_previous_manifest(str(bad_json))

        non_dict = self.root / "array.json"
        non_dict.write_text("[1, 2, 3]", encoding="utf-8")
        with self.assertRaises(bc.CatalogValidationError):
            bc.load_previous_manifest(str(non_dict))

        class _BrokenHandler(BaseHTTPRequestHandler):
            def log_message(self, format: str, *args: object) -> None:  # noqa: A002
                return

            def do_GET(self) -> None:  # noqa: N802
                self.send_response(200)
                self.end_headers()
                self.wfile.write(b"<html>not json</html>")

        server = ThreadingHTTPServer(("127.0.0.1", 0), _BrokenHandler)
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        try:
            port = server.server_address[1]
            with self.assertRaises(bc.CatalogValidationError):
                bc.load_previous_manifest(f"http://127.0.0.1:{port}/manifest.json")
        finally:
            server.shutdown()
            server.server_close()

    def test_overrides_and_region_search_indexes(self) -> None:
        in_dir = self.root / "input_enriched"
        out_dir = self.root / "site_enriched"
        in_dir.mkdir()
        g_bytes, g0_bytes, g1_bytes = _make_sample_dataset(version="v200")
        (in_dir / "g.json").write_bytes(g_bytes)
        (in_dir / "g0.json").write_bytes(g0_bytes)
        (in_dir / "g1.json").write_bytes(g1_bytes)

        overrides_path = REPO_ROOT / "data" / "catalog_overrides.json"
        bc.build_catalog(
            output_dir=out_dir,
            input_dir=in_dir,
            overrides_file=overrides_path,
            min_works=3,
            min_spots=4,
        )

        manifest = json.loads(
            (out_dir / "catalog" / "manifest.json").read_text(encoding="utf-8")
        )
        self.assertEqual(manifest["searchIndexPath"], "search/works_index.json")
        self.assertEqual(manifest["regionsIndexPath"], "spatial/regions_index.json")
        self.assertEqual(manifest["overridesPath"], "overrides.json")
        for key in ("spatial/regions_index.json", "search/works_index.json", "overrides.json"):
            self.assertIn(key, manifest["files"])
            raw = (out_dir / "catalog" / key).read_bytes()
            self.assertEqual(hashlib.sha256(raw).hexdigest(), manifest["files"][key]["sha256"])

        regions_idx = json.loads(
            (out_dir / "catalog" / "spatial" / "regions_index.json").read_text(encoding="utf-8")
        )
        self.assertEqual(regions_idx["regions"]["JP-26"]["zhHant"], "京都府")
        self.assertEqual(regions_idx["regions"]["JP-26"]["spotCount"], 2)
        self.assertEqual(regions_idx["regions"]["JP-26"]["cells"], ["34_135"])
        self.assertEqual(regions_idx["regions"]["JP-13"]["spotCount"], 1)

        works_idx = json.loads(
            (out_dir / "catalog" / "search" / "works_index.json").read_text(encoding="utf-8")
        )
        by_id = {w["id"]: w for w in works_idx["works"]}
        self.assertEqual(by_id["115908"]["r"], ["JP-26"])
        self.assertIn("吹響吧！上低音號", by_id["115908"]["a"])
        self.assertIn("Hibike! Euphonium", by_id["115908"]["a"])

        # Rebuilding with the same datasetVersion AND same overrides skips cleanly;
        # changing overrides forces rebuild without bumping g.json version.
        skipped = bc.build_catalog(
            output_dir=out_dir,
            input_dir=in_dir,
            previous_manifest_ref=str(out_dir / "catalog" / "manifest.json"),
            overrides_file=overrides_path,
            min_works=3,
            min_spots=4,
        )
        self.assertFalse(skipped["changed"])

        modified_overrides = self.root / "overrides_mod.json"
        modified_overrides.write_text(
            json.dumps({"schema": 1, "workAliases": {"120001": ["你的名字繁中"]}, "spotOverrides": {}}),
            encoding="utf-8",
        )
        rebuilt = bc.build_catalog(
            output_dir=out_dir,
            input_dir=in_dir,
            previous_manifest_ref=str(out_dir / "catalog" / "manifest.json"),
            overrides_file=modified_overrides,
            min_works=3,
            min_spots=4,
        )
        self.assertTrue(rebuilt["changed"])


if __name__ == "__main__":
    unittest.main()
