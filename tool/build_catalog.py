#!/usr/bin/env python3
"""Build, validate, and spatially shard Anitabi static catalog snapshots.

Outputs a self-contained static directory ready for GitHub Pages / CDN hosting:
  - catalog/d/g.json, g0.json .. g{N-1}.json   (verified raw upstream mirror)
  - catalog/spatial/grid_index.json             (1x1 deg cell catalog + SHA-256)
  - catalog/spatial/cells/{lat}_{lng}.json      (compact spatial shards)
  - catalog/manifest.json                       (dataset metadata & checksums)
  - catalog/NOTICE.md                           (CC BY-NC-SA 4.0 attribution)
  - .nojekyll, index.html

Uses only the Python 3 standard library so CI runners need zero pip installs.
"""

from __future__ import annotations

import argparse
from dataclasses import dataclass, field
from datetime import datetime, timezone
import gzip
import hashlib
import html
import json
import math
from pathlib import Path
import shutil
import sys
import tempfile
import time
from typing import Any
import urllib.error
import urllib.request

_TOOL_DIR = Path(__file__).resolve().parent
if str(_TOOL_DIR) not in sys.path:
    sys.path.insert(0, str(_TOOL_DIR))
import geo_regions  # noqa: E402

SCHEMA_VERSION = 1
CELL_SIZE_DEG = 1
USER_AGENT = "trip_planner (+https://github.com/bullyee/trip_planner)"
DEFAULT_BASE_URLS = [
    "https://w.junreimap.com/d",
    "https://ww.anitabi.cn/d",
    "https://www.anitabi.cn/d",
]
ANITABI_LICENSE = "CC BY-NC-SA 4.0"
ANITABI_ATTRIBUTION = (
    "Anitabi (https://www.anitabi.cn) & contributors — CC BY-NC-SA 4.0"
)


class CatalogValidationError(RuntimeError):
    """Raised when upstream data fails schema, size, or regression checks."""


@dataclass(frozen=True)
class ParsedSpot:
    work_id: str
    spot_id: str
    lat: float
    lng: float
    priority: int


@dataclass(frozen=True)
class ParsedWork:
    work_id: str
    title: str
    cn_title: str | None
    en_title: str | None = None
    city: str | None = None
    short_alias: str | None = None
    spots: list[ParsedSpot] = field(default_factory=list)


def _clean_str(value: Any) -> str | None:
    if not isinstance(value, str):
        return None
    stripped = value.strip()
    return stripped or None


def _is_finite_number(value: Any) -> bool:
    return (
        isinstance(value, (int, float))
        and not isinstance(value, bool)
        and math.isfinite(float(value))
    )


def _sha256_hex(raw: bytes) -> str:
    return hashlib.sha256(raw).hexdigest()


class UpstreamFetcher:
    """Polite multi-mirror JSON fetcher following CLAUDE.md Anitabi etiquette."""

    def __init__(
        self,
        base_urls: list[str],
        *,
        user_agent: str = USER_AGENT,
        timeout: float = 45.0,
        request_delay: float = 0.5,
    ) -> None:
        self.base_urls = [u.rstrip("/") for u in base_urls if u.strip()]
        if not self.base_urls:
            raise CatalogValidationError("No upstream base URLs configured.")
        self.user_agent = user_agent
        self.timeout = timeout
        self.request_delay = max(0.0, request_delay)
        self.preferred_host_idx = 0
        self.blocked_hosts: set[int] = set()
        self.active_host: str | None = None
        self._requests_sent = 0

    def fetch_from_host(self, host_idx: int, filename: str) -> bytes:
        """Fetches a static JSON array file strictly from mirror `host_idx`."""
        if host_idx in self.blocked_hosts:
            raise CatalogValidationError(
                f"{self.base_urls[host_idx]} was previously blocked (403/429)."
            )
        if self._requests_sent > 0 and self.request_delay > 0:
            time.sleep(self.request_delay)

        base = self.base_urls[host_idx]
        url = f"{base}/{filename}"
        self._requests_sent += 1
        try:
            req = urllib.request.Request(
                url,
                headers={
                    "User-Agent": self.user_agent,
                    "Accept-Encoding": "gzip",
                },
            )
            with urllib.request.urlopen(req, timeout=self.timeout) as resp:
                status = getattr(resp, "status", 200)
                raw = resp.read()
                encoding = (resp.headers.get("Content-Encoding") or "").lower()
                if "gzip" in encoding:
                    raw = gzip.decompress(raw)
        except urllib.error.HTTPError as err:
            if err.code in (403, 429):
                self.blocked_hosts.add(host_idx)
            err.close()
            raise CatalogValidationError(f"{url}: HTTP {err.code}") from err
        except Exception as err:  # noqa: BLE001
            raise CatalogValidationError(f"{url}: {err}") from err

        if status != 200:
            raise CatalogValidationError(f"{url}: HTTP {status}")
        if not raw.lstrip().startswith(b"["):
            raise CatalogValidationError(
                f"{url}: non-array response (landing/HTML page)"
            )
        self.preferred_host_idx = host_idx
        self.active_host = base
        return raw

    def fetch_json_array_bytes(self, filename: str) -> tuple[bytes, str]:
        """Fetches a static JSON array file across mirrors, returning (bytes, host)."""
        count = len(self.base_urls)
        errors: list[str] = []
        for offset in range(count):
            idx = (self.preferred_host_idx + offset) % count
            if idx in self.blocked_hosts:
                continue
            try:
                return self.fetch_from_host(idx, filename), self.base_urls[idx]
            except CatalogValidationError as err:
                errors.append(str(err))

        raise CatalogValidationError(
            f"All upstream mirrors failed for {filename}: {'; '.join(errors)}"
        )


def parse_and_validate_index(
    raw_bytes: bytes,
) -> tuple[list[ParsedWork], int, str, int]:
    """Parses Anitabi g.json -> (works, page_size, version, raw_work_count)."""
    try:
        decoded = json.loads(raw_bytes.decode("utf-8"))
    except Exception as err:
        raise CatalogValidationError(f"g.json is not valid UTF-8 JSON: {err}") from err

    if not isinstance(decoded, list) or len(decoded) < 2:
        raise CatalogValidationError(
            "g.json must be a JSON array [works, pageSize, version]."
        )

    raw_works = decoded[0]
    page_size = decoded[1]
    if not isinstance(raw_works, list):
        raise CatalogValidationError("g.json[0] (works) must be a list.")
    if not isinstance(page_size, int) or isinstance(page_size, bool) or page_size <= 0:
        raise CatalogValidationError(
            f"g.json[1] (pageSize) must be a positive integer, got {page_size!r}."
        )
    version = str(decoded[2]) if len(decoded) > 2 and decoded[2] is not None else "0"

    parsed_works: list[ParsedWork] = []
    for raw in raw_works:
        if not isinstance(raw, list) or not raw:
            continue
        raw_id = raw[0]
        if raw_id is None or isinstance(raw_id, bool):
            continue
        work_id = str(raw_id).strip()
        if not work_id:
            continue

        cn_title = _clean_str(raw[1]) if len(raw) > 1 else None
        en_title = _clean_str(raw[2]) if len(raw) > 2 else None
        jp_title = _clean_str(raw[3]) if len(raw) > 3 else None
        city = _clean_str(raw[4]) if len(raw) > 4 else None
        short_alias = _clean_str(raw[17]) if len(raw) > 17 else None
        title = jp_title or cn_title or en_title or work_id
        if cn_title == title:
            cn_title = None
        if en_title in (title, cn_title):
            en_title = None
        if short_alias in (title, cn_title, en_title):
            short_alias = None

        spots: list[ParsedSpot] = []
        flat = raw[12] if len(raw) > 12 and isinstance(raw[12], list) else []
        j = 0
        while j + 2 < len(flat):
            raw_lat = flat[j + 1]
            raw_lng = flat[j + 2]
            if _is_finite_number(raw_lat) and _is_finite_number(raw_lng):
                lat = float(raw_lat)
                lng = float(raw_lng)
                if (lat != 0.0 or lng != 0.0) and -90.0 <= lat <= 90.0 and -180.0 <= lng <= 180.0:
                    raw_prio = flat[j + 3] if j + 3 < len(flat) else 0
                    prio = int(raw_prio) if _is_finite_number(raw_prio) else 0
                    spots.append(
                        ParsedSpot(
                            work_id=work_id,
                            spot_id=str(flat[j]),
                            lat=lat,
                            lng=lng,
                            priority=prio,
                        )
                    )
            j += 4

        parsed_works.append(
            ParsedWork(
                work_id=work_id,
                title=title,
                cn_title=cn_title,
                en_title=en_title,
                city=city,
                short_alias=short_alias,
                spots=spots,
            )
        )

    return parsed_works, page_size, version, len(raw_works)


def validate_detail_page(raw_bytes: bytes, page_index: int) -> set[str]:
    """Validates g{n}.json structure and returns the set of work IDs found."""
    try:
        decoded = json.loads(raw_bytes.decode("utf-8"))
    except Exception as err:
        raise CatalogValidationError(
            f"g{page_index}.json is not valid UTF-8 JSON: {err}"
        ) from err
    if not isinstance(decoded, list) or not decoded:
        raise CatalogValidationError(
            f"g{page_index}.json must be a non-empty JSON list."
        )
    work_ids: set[str] = set()
    for entry in decoded:
        if not isinstance(entry, list) or len(entry) < 3:
            raise CatalogValidationError(
                f"g{page_index}.json contains malformed work entry."
            )
        raw_id = entry[0]
        if raw_id is not None and not isinstance(raw_id, bool):
            wid = str(raw_id).strip()
            if wid:
                work_ids.add(wid)
    return work_ids


def load_previous_manifest(source: str | None) -> dict[str, Any] | None:
    """Loads previous manifest JSON from a local path or HTTPS URL (404 -> None)."""
    if not source:
        return None
    trimmed = source.strip()
    if not trimmed:
        return None
    if trimmed.startswith(("http://", "https://")):
        req = urllib.request.Request(trimmed, headers={"User-Agent": USER_AGENT})
        try:
            with urllib.request.urlopen(req, timeout=20) as resp:
                raw_bytes = resp.read()
        except urllib.error.HTTPError as err:
            err.close()
            if err.code == 404:
                return None
            raise CatalogValidationError(
                f"Failed to fetch previous manifest {trimmed}: HTTP {err.code}"
            ) from err
        except (urllib.error.URLError, TimeoutError, OSError) as err:
            raise CatalogValidationError(
                f"Failed to fetch previous manifest {trimmed}: {err}"
            ) from err
        try:
            decoded = json.loads(raw_bytes.decode("utf-8"))
        except (UnicodeDecodeError, json.JSONDecodeError) as err:
            raise CatalogValidationError(
                f"Invalid JSON in previous manifest {trimmed}: {err}"
            ) from err
        if not isinstance(decoded, dict):
            raise CatalogValidationError(
                f"Previous manifest {trimmed} must be a JSON object."
            )
        return decoded

    path = Path(trimmed)
    if not path.exists():
        return None
    try:
        decoded = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeDecodeError, json.JSONDecodeError) as err:
        raise CatalogValidationError(
            f"Failed to read previous manifest {path}: {err}"
        ) from err
    if not isinstance(decoded, dict):
        raise CatalogValidationError(
            f"Previous manifest {path} must be a JSON object."
        )
    return decoded


def write_github_output(path: Path | None, values: dict[str, Any]) -> None:
    if path is None:
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("a", encoding="utf-8") as fh:
        for k, v in values.items():
            fh.write(f"{k}={v}\n")


def _cell_id(lat: float, lng: float) -> str:
    # Clamp +90 / +180 boundary into valid cell range cleanly.
    cell_lat = math.floor(lat)
    cell_lng = math.floor(lng)
    if cell_lng >= 180:
        cell_lng = -180
    return f"{cell_lat}_{cell_lng}"


def _build_spatial_shards(
    works: list[ParsedWork],
    version: str,
    cells_dir: Path,
) -> tuple[dict[str, dict[str, Any]], bytes]:
    cells_dir.mkdir(parents=True, exist_ok=True)

    # Group spots & work metadata by 1x1 degree cell.
    cell_works: dict[str, dict[str, ParsedWork]] = {}
    cell_spots: dict[str, list[ParsedSpot]] = {}

    for work in works:
        for spot in work.spots:
            cid = _cell_id(spot.lat, spot.lng)
            cell_works.setdefault(cid, {})[work.work_id] = work
            cell_spots.setdefault(cid, []).append(spot)

    cells_meta: dict[str, dict[str, Any]] = {}
    for cid in sorted(cell_spots.keys()):
        w_map = cell_works[cid]
        sorted_works: dict[str, dict[str, Any]] = {}
        for wid in sorted(w_map.keys()):
            w = w_map[wid]
            entry: dict[str, Any] = {
                "t": w.title,
                "n": len(w.spots),
            }
            if w.cn_title is not None:
                entry["cn"] = w.cn_title
            sorted_works[wid] = entry

        spots_sorted = sorted(
            cell_spots[cid], key=lambda s: (s.work_id, s.spot_id)
        )
        compact_spots = [
            [s.work_id, s.spot_id, s.lat, s.lng, s.priority]
            for s in spots_sorted
        ]

        payload = {
            "schema": SCHEMA_VERSION,
            "cell": cid,
            "version": version,
            "works": sorted_works,
            "spots": compact_spots,
        }
        cell_bytes = json.dumps(
            payload, ensure_ascii=False, separators=(",", ":")
        ).encode("utf-8")
        (cells_dir / f"{cid}.json").write_bytes(cell_bytes)

        cells_meta[cid] = {
            "w": len(sorted_works),
            "s": len(compact_spots),
            "b": len(cell_bytes),
            "sha256": _sha256_hex(cell_bytes),
        }

    grid_index = {
        "schema": SCHEMA_VERSION,
        "cellSizeDeg": CELL_SIZE_DEG,
        "version": version,
        "cells": cells_meta,
    }
    grid_bytes = json.dumps(
        grid_index, ensure_ascii=False, separators=(",", ":")
    ).encode("utf-8")
    return cells_meta, grid_bytes


def _write_notice_and_site(
    stage_dir: Path,
    manifest: dict[str, Any],
) -> None:
    catalog_dir = stage_dir / "catalog"
    notice = (
        "# Pilgrimage Catalog Snapshot Notice\n\n"
        f"- **Data Source**: [Anitabi](https://www.anitabi.cn)\n"
        f"- **License**: [{ANITABI_LICENSE}](https://creativecommons.org/licenses/by-nc-sa/4.0/)\n"
        f"- **Dataset Version**: `{manifest['datasetVersion']}`\n"
        f"- **Generated At**: `{manifest['generatedAt']}`\n"
        f"- **Works**: {manifest['workCount']} | **Spots**: {manifest['spotCount']} | **Spatial Cells**: {manifest['cellCount']}\n\n"
        "All pilgrimage spot metadata and coordinates originate from Anitabi and its "
        "community contributors under **CC BY-NC-SA 4.0** (NonCommercial-ShareAlike). "
        "The `spatial/` shards (`spatial/grid_index.json` and `spatial/cells/*.json`) "
        "are transformed (1°×1° coordinate-bucketed compact JSON) derivatives of "
        "Anitabi's static dataset and are distributed under the same **CC BY-NC-SA 4.0** "
        "license. First-party curated routes created for Trip Planner remain cleanly separated.\n"
    )
    (catalog_dir / "NOTICE.md").write_text(notice, encoding="utf-8")
    (stage_dir / ".nojekyll").write_text("", encoding="utf-8")

    escaped_ver = html.escape(str(manifest["datasetVersion"]))
    escaped_gen = html.escape(str(manifest["generatedAt"]))
    index_html = (
        "<!doctype html>\n"
        '<html lang="en">\n'
        "<head>\n"
        '  <meta charset="utf-8">\n'
        "  <title>Trip Planner Pilgrimage Catalog Mirror</title>\n"
        "</head>\n"
        "<body>\n"
        "  <h1>Trip Planner Pilgrimage Catalog Snapshot</h1>\n"
        f"  <p>Dataset version: <code>{escaped_ver}</code> | Generated: <code>{escaped_gen}</code></p>\n"
        f"  <p>Works: {manifest['workCount']} | Spots: {manifest['spotCount']} | Spatial cells: {manifest['cellCount']}</p>\n"
        '  <p><a href="catalog/manifest.json">manifest.json</a> · '
        '<a href="catalog/spatial/grid_index.json">spatial/grid_index.json</a> · '
        '<a href="catalog/NOTICE.md">NOTICE.md</a></p>\n'
        f"  <p>License: {ANITABI_LICENSE} ({html.escape(ANITABI_ATTRIBUTION)})</p>\n"
        "</body>\n"
        "</html>\n"
    )
    (stage_dir / "index.html").write_text(index_html, encoding="utf-8")


def _atomic_swap_dir(stage_dir: Path, output_dir: Path) -> None:
    backup_dir: Path | None = None
    if output_dir.exists():
        backup_dir = Path(
            tempfile.mkdtemp(dir=output_dir.parent, prefix=".catalog_backup_")
        )
        # Remove empty mkdtemp dir so rename works on both Windows and POSIX.
        backup_dir.rmdir()
        output_dir.rename(backup_dir)
    try:
        stage_dir.rename(output_dir)
    except Exception:
        if backup_dir is not None and backup_dir.exists() and not output_dir.exists():
            backup_dir.rename(output_dir)
        raise
    else:
        if backup_dir is not None and backup_dir.exists():
            shutil.rmtree(backup_dir, ignore_errors=True)


def load_overrides(path: Path | None) -> tuple[dict[str, Any] | None, str | None]:
    """Loads & validates first-party catalog_overrides.json (kept separate from Anitabi data)."""
    if path is None:
        return None, None
    if not path.exists():
        raise CatalogValidationError(f"Overrides file not found: {path}")
    try:
        decoded = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeDecodeError, json.JSONDecodeError) as err:
        raise CatalogValidationError(f"Invalid overrides JSON {path}: {err}") from err
    if not isinstance(decoded, dict) or decoded.get("schema") != 1:
        raise CatalogValidationError(
            f"Overrides file {path} must be a JSON object with schema == 1."
        )
    aliases = decoded.get("workAliases") or {}
    spot_overrides = decoded.get("spotOverrides") or {}
    if not isinstance(aliases, dict) or not isinstance(spot_overrides, dict):
        raise CatalogValidationError(
            f"Overrides file {path} must contain object workAliases and spotOverrides."
        )
    normalized = {
        "schema": 1,
        "workAliases": {
            str(k): [str(a).strip() for a in v if isinstance(a, str) and a.strip()]
            for k, v in sorted(aliases.items())
            if isinstance(v, list)
        },
        "spotOverrides": dict(sorted(spot_overrides.items())),
    }
    encoded = json.dumps(normalized, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    return normalized, _sha256_hex(encoded)


def _build_region_and_search_indexes(
    works: list[ParsedWork],
    version: str,
    overrides: dict[str, Any] | None,
) -> tuple[bytes, bytes]:
    region_works: dict[str, set[str]] = {}
    region_spots: dict[str, int] = {}
    region_cells: dict[str, set[str]] = {}
    work_regions: dict[str, set[str]] = {}

    for work in works:
        for spot in work.spots:
            code = geo_regions.resolve_region(spot.lat, spot.lng, city_hint=work.city)
            if code is None:
                continue
            region_works.setdefault(code, set()).add(work.work_id)
            region_spots[code] = region_spots.get(code, 0) + 1
            region_cells.setdefault(code, set()).add(_cell_id(spot.lat, spot.lng))
            work_regions.setdefault(work.work_id, set()).add(code)

    regions_out: dict[str, dict[str, Any]] = {}
    for code in sorted(region_works.keys()):
        meta = geo_regions.region_metadata(code)
        regions_out[code] = {
            **meta,
            "workCount": len(region_works[code]),
            "spotCount": region_spots[code],
            "cells": sorted(region_cells[code]),
        }

    regions_bytes = json.dumps(
        {
            "schema": SCHEMA_VERSION,
            "version": version,
            "regions": regions_out,
        },
        ensure_ascii=False,
        separators=(",", ":"),
    ).encode("utf-8")

    alias_map: dict[str, list[str]] = (
        overrides.get("workAliases", {}) if overrides else {}
    )
    works_index: list[dict[str, Any]] = []
    for work in sorted(works, key=lambda w: w.work_id):
        aliases: list[str] = []
        seen_lower = {
            t.lower()
            for t in (work.title, work.cn_title, work.en_title)
            if isinstance(t, str) and t
        }
        candidates = [
            *( [work.short_alias] if work.short_alias else [] ),
            *alias_map.get(work.work_id, []),
        ]
        for alias in candidates:
            cleaned = alias.strip()
            if not cleaned or cleaned.lower() in seen_lower:
                continue
            seen_lower.add(cleaned.lower())
            aliases.append(cleaned)

        entry: dict[str, Any] = {
            "id": work.work_id,
            "t": work.title,
            "n": len(work.spots),
        }
        if work.cn_title is not None:
            entry["cn"] = work.cn_title
        if work.en_title is not None:
            entry["en"] = work.en_title
        if aliases:
            entry["a"] = aliases
        if work.city is not None:
            entry["c"] = work.city
        reg_list = sorted(work_regions.get(work.work_id, ()))
        if reg_list:
            entry["r"] = reg_list
        works_index.append(entry)

    works_bytes = json.dumps(
        {
            "schema": SCHEMA_VERSION,
            "version": version,
            "works": works_index,
        },
        ensure_ascii=False,
        separators=(",", ":"),
    ).encode("utf-8")
    return regions_bytes, works_bytes


def _build_from_single_source(
    *,
    output_dir: Path,
    prev: dict[str, Any] | None,
    upstream_host: str,
    fetch_file: Any,
    min_works: int,
    min_spots: int,
    max_drop_ratio: float,
    force: bool,
    github_output: Path | None,
    overrides: dict[str, Any] | None = None,
    overrides_sha256: str | None = None,
) -> dict[str, Any]:
    g_bytes = fetch_file("g.json")
    works, page_size, version, raw_work_count = parse_and_validate_index(g_bytes)
    work_count = len(works)
    spot_count = sum(len(w.spots) for w in works)

    if work_count < min_works:
        raise CatalogValidationError(
            f"Work count {work_count} below minimum threshold {min_works}."
        )
    if spot_count < min_spots:
        raise CatalogValidationError(
            f"Spot count {spot_count} below minimum threshold {min_spots}."
        )

    if (
        prev is not None
        and not force
        and str(version) == str(prev.get("datasetVersion"))
        and prev.get("schemaVersion") == SCHEMA_VERSION
        and prev.get("overridesSha256") == overrides_sha256
    ):
        result = {
            "changed": False,
            "datasetVersion": version,
            "workCount": work_count,
            "spotCount": spot_count,
            "cellCount": prev.get("cellCount", 0),
        }
        write_github_output(
            github_output,
            {
                "changed": "false",
                "dataset_version": version,
                "work_count": work_count,
                "spot_count": spot_count,
                "cell_count": result["cellCount"],
            },
        )
        return result

    if prev is not None:
        prev_works = prev.get("workCount") or 0
        prev_spots = prev.get("spotCount") or 0
        if prev_works > 0 and work_count < prev_works * (1.0 - max_drop_ratio):
            raise CatalogValidationError(
                f"Work count dropped unexpectedly from {prev_works} to {work_count} "
                f"(exceeds max_drop_ratio={max_drop_ratio})."
            )
        if prev_spots > 0 and spot_count < prev_spots * (1.0 - max_drop_ratio):
            raise CatalogValidationError(
                f"Spot count dropped unexpectedly from {prev_spots} to {spot_count} "
                f"(exceeds max_drop_ratio={max_drop_ratio})."
            )

    page_count = math.ceil(raw_work_count / page_size) if raw_work_count else 0

    output_dir.parent.mkdir(parents=True, exist_ok=True)
    stage_dir = Path(tempfile.mkdtemp(dir=output_dir.parent, prefix=".catalog_stage_"))
    try:
        catalog_dir = stage_dir / "catalog"
        d_dir = catalog_dir / "d"
        spatial_dir = catalog_dir / "spatial"
        d_dir.mkdir(parents=True, exist_ok=True)
        spatial_dir.mkdir(parents=True, exist_ok=True)

        files_meta: dict[str, dict[str, Any]] = {}
        (d_dir / "g.json").write_bytes(g_bytes)
        files_meta["d/g.json"] = {
            "bytes": len(g_bytes),
            "sha256": _sha256_hex(g_bytes),
        }

        page_work_ids: set[str] = set()
        for page in range(page_count):
            filename = f"g{page}.json"
            page_bytes = fetch_file(filename)
            page_work_ids.update(validate_detail_page(page_bytes, page))
            (d_dir / filename).write_bytes(page_bytes)
            files_meta[f"d/{filename}"] = {
                "bytes": len(page_bytes),
                "sha256": _sha256_hex(page_bytes),
            }

        index_work_ids = {w.work_id for w in works}
        if index_work_ids:
            matched = len(index_work_ids & page_work_ids)
            if matched < len(index_work_ids) * 0.95:
                raise CatalogValidationError(
                    f"Detail pages only cover {matched}/{len(index_work_ids)} index works "
                    "(possible cross-version page mismatch)."
                )

        cells_meta, grid_bytes = _build_spatial_shards(
            works, version, spatial_dir / "cells"
        )
        (spatial_dir / "grid_index.json").write_bytes(grid_bytes)
        files_meta["spatial/grid_index.json"] = {
            "bytes": len(grid_bytes),
            "sha256": _sha256_hex(grid_bytes),
        }

        regions_bytes, works_index_bytes = _build_region_and_search_indexes(
            works, version, overrides
        )
        (spatial_dir / "regions_index.json").write_bytes(regions_bytes)
        files_meta["spatial/regions_index.json"] = {
            "bytes": len(regions_bytes),
            "sha256": _sha256_hex(regions_bytes),
        }

        search_dir = catalog_dir / "search"
        search_dir.mkdir(parents=True, exist_ok=True)
        (search_dir / "works_index.json").write_bytes(works_index_bytes)
        files_meta["search/works_index.json"] = {
            "bytes": len(works_index_bytes),
            "sha256": _sha256_hex(works_index_bytes),
        }

        if overrides is not None:
            overrides_bytes = json.dumps(
                overrides, ensure_ascii=False, indent=2
            ).encode("utf-8")
            (catalog_dir / "overrides.json").write_bytes(overrides_bytes)
            files_meta["overrides.json"] = {
                "bytes": len(overrides_bytes),
                "sha256": _sha256_hex(overrides_bytes),
            }

        generated_at = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        manifest: dict[str, Any] = {
            "schemaVersion": SCHEMA_VERSION,
            "datasetVersion": version,
            "generatedAt": generated_at,
            "upstreamHost": upstream_host,
            "license": ANITABI_LICENSE,
            "attribution": ANITABI_ATTRIBUTION,
            "workCount": work_count,
            "spotCount": spot_count,
            "pageSize": page_size,
            "pageCount": page_count,
            "cellCount": len(cells_meta),
            "spatial": {
                "cellSizeDeg": CELL_SIZE_DEG,
                "gridIndexPath": "spatial/grid_index.json",
                "regionsIndexPath": "spatial/regions_index.json",
                "cellsPathPrefix": "spatial/cells",
            },
            "searchIndexPath": "search/works_index.json",
            "regionsIndexPath": "spatial/regions_index.json",
            "files": files_meta,
        }
        if overrides is not None:
            manifest["overridesPath"] = "overrides.json"
        if overrides_sha256 is not None:
            manifest["overridesSha256"] = overrides_sha256
        manifest_bytes = json.dumps(
            manifest, ensure_ascii=False, indent=2
        ).encode("utf-8")
        (catalog_dir / "manifest.json").write_bytes(manifest_bytes)
        _write_notice_and_site(stage_dir, manifest)

        _atomic_swap_dir(stage_dir, output_dir)
    except Exception:
        shutil.rmtree(stage_dir, ignore_errors=True)
        raise

    write_github_output(
        github_output,
        {
            "changed": "true",
            "dataset_version": version,
            "work_count": work_count,
            "spot_count": spot_count,
            "cell_count": len(cells_meta),
        },
    )
    return {
        "changed": True,
        **manifest,
    }


def build_catalog(
    *,
    output_dir: Path,
    input_dir: Path | None = None,
    base_urls: list[str] | None = None,
    previous_manifest_ref: str | None = None,
    overrides_file: Path | None = None,
    min_works: int = 500,
    min_spots: int = 10000,
    max_drop_ratio: float = 0.15,
    request_delay: float = 0.5,
    force: bool = False,
    github_output: Path | None = None,
) -> dict[str, Any]:
    prev = load_previous_manifest(previous_manifest_ref)
    overrides, overrides_sha256 = load_overrides(overrides_file)

    if input_dir is not None:
        def _read_local(filename: str) -> bytes:
            path = input_dir / filename
            if not path.exists():
                raise CatalogValidationError(f"Missing {path}")
            return path.read_bytes()

        return _build_from_single_source(
            output_dir=output_dir,
            prev=prev,
            upstream_host=f"local://{input_dir}",
            fetch_file=_read_local,
            min_works=min_works,
            min_spots=min_spots,
            max_drop_ratio=max_drop_ratio,
            force=force,
            github_output=github_output,
            overrides=overrides,
            overrides_sha256=overrides_sha256,
        )

    fetcher = UpstreamFetcher(
        base_urls or DEFAULT_BASE_URLS,
        request_delay=request_delay,
    )
    errors: list[str] = []
    for host_idx in range(len(fetcher.base_urls)):
        if host_idx in fetcher.blocked_hosts:
            continue
        try:
            return _build_from_single_source(
                output_dir=output_dir,
                prev=prev,
                upstream_host=fetcher.base_urls[host_idx],
                fetch_file=lambda name, idx=host_idx: fetcher.fetch_from_host(idx, name),
                min_works=min_works,
                min_spots=min_spots,
                max_drop_ratio=max_drop_ratio,
                force=force,
                github_output=github_output,
                overrides=overrides,
                overrides_sha256=overrides_sha256,
            )
        except CatalogValidationError as err:
            errors.append(str(err))

    raise CatalogValidationError(
        f"All upstream mirrors failed to deliver a consistent snapshot: {'; '.join(errors)}"
    )


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Build validated Anitabi snapshot + spatial grid shards."
    )
    parser.add_argument("--output-dir", required=True, help="Target site root.")
    parser.add_argument(
        "--input-dir",
        help="Optional local directory containing g.json and gN.json instead of HTTP.",
    )
    parser.add_argument(
        "--base-urls",
        help="Comma-separated upstream /d base URLs.",
    )
    parser.add_argument(
        "--previous-manifest",
        help="Previous manifest path or HTTPS URL for version skip & regression guard.",
    )
    parser.add_argument(
        "--overrides-file",
        help="Optional first-party catalog_overrides.json (aliases & spot overrides).",
    )
    parser.add_argument("--min-works", type=int, default=500)
    parser.add_argument("--min-spots", type=int, default=10000)
    parser.add_argument("--max-drop-ratio", type=float, default=0.15)
    parser.add_argument("--request-delay", type=float, default=0.5)
    parser.add_argument("--force", action="store_true")
    parser.add_argument("--github-output", help="Path to $GITHUB_OUTPUT file.")

    args = parser.parse_args(argv)
    base_urls = (
        [u.strip() for u in args.base_urls.split(",") if u.strip()]
        if args.base_urls
        else None
    )

    try:
        summary = build_catalog(
            output_dir=Path(args.output_dir),
            input_dir=Path(args.input_dir) if args.input_dir else None,
            base_urls=base_urls,
            previous_manifest_ref=args.previous_manifest,
            overrides_file=Path(args.overrides_file) if args.overrides_file else None,
            min_works=args.min_works,
            min_spots=args.min_spots,
            max_drop_ratio=args.max_drop_ratio,
            request_delay=args.request_delay,
            force=args.force,
            github_output=Path(args.github_output) if args.github_output else None,
        )
    except CatalogValidationError as err:
        print(f"ERROR: {err}", file=sys.stderr)
        return 1

    print(
        f"Catalog sync complete: changed={summary['changed']}, "
        f"version={summary['datasetVersion']}, works={summary['workCount']}, "
        f"spots={summary['spotCount']}, cells={summary['cellCount']}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
