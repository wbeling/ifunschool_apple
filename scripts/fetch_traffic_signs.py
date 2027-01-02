#!/usr/bin/env python3
"""Fetch verified Wikimedia Commons server-rendered PNGs for traffic signs.

Usage:
    python3 scripts/fetch_traffic_signs.py [--region eu|pl|us | --all] [--force] [key1 key2 ...]

Queries the MediaWiki API in batches of <=50 titles with iiurlwidth=960,
updates the region's source manifest with verified source_url, svg_url,
and license metadata, and saves PNGs to /tmp/traffic_signs_raw/<region>/<key>.png.
"""
import argparse
import json
import pathlib
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

UA = "iFunSchoolRoadSigns/1.0 (https://beling.pl; educational quiz app)"
API = "https://commons.wikimedia.org/w/api.php"
THUMB_WIDTH = 960
PNG_MAGIC = b"\x89PNG\r\n\x1a\n"
SCRIPTS_DIR = pathlib.Path(__file__).resolve().parent

REGION_MANIFESTS = {
    "eu": SCRIPTS_DIR / "traffic_signs_sources.json",
    "pl": SCRIPTS_DIR / "traffic_signs_sources_pl.json",
    "us": SCRIPTS_DIR / "traffic_signs_sources_us.json",
}
RAW_ROOT = pathlib.Path("/tmp/traffic_signs_raw")


def api_query(params: dict) -> dict:
    params = dict(params)
    params["format"] = "json"
    url = API + "?" + urllib.parse.urlencode(params)
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    for attempt in range(5):
        try:
            with urllib.request.urlopen(req, timeout=30) as resp:
                return json.loads(resp.read().decode("utf-8"))
        except urllib.error.HTTPError as e:
            if e.code in (429, 500, 502, 503, 504):
                wait = 2.0 * (2 ** attempt)
                print(f"  HTTP {e.code} on API call, retrying in {wait:.1f}s...", flush=True)
                time.sleep(wait)
                continue
            raise
        except Exception as e:
            wait = 1.5 * (attempt + 1)
            print(f"  API error ({e}), retrying in {wait:.1f}s...", flush=True)
            time.sleep(wait)
    raise RuntimeError(f"API call failed after retries: {params}")


def download_png(url: str, dest: pathlib.Path) -> None:
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    for attempt in range(5):
        try:
            with urllib.request.urlopen(req, timeout=45) as resp:
                data = resp.read()
            if not data.startswith(PNG_MAGIC):
                raise ValueError(f"Downloaded bytes are not PNG (got {data[:16]!r})")
            dest.write_bytes(data)
            return
        except urllib.error.HTTPError as e:
            if e.code in (429, 500, 502, 503, 504):
                wait = 2.0 * (2 ** attempt)
                retry_after = e.headers.get("Retry-After") if e.headers else None
                if retry_after and retry_after.isdigit():
                    wait = max(wait, float(retry_after))
                print(f"  HTTP {e.code} for {dest.name}, retrying in {wait:.1f}s...", flush=True)
                time.sleep(wait)
                continue
            raise
        except Exception as e:
            wait = 1.5 * (attempt + 1)
            print(f"  Download error for {dest.name} ({e}), retrying in {wait:.1f}s...", flush=True)
            time.sleep(wait)
    raise RuntimeError(f"Failed to download {url} -> {dest}")


def fetch_region(region: str, force: bool, subset_keys: list[str]) -> int:
    manifest_path = REGION_MANIFESTS[region]
    if not manifest_path.exists():
        print(f"Missing manifest for region '{region}': {manifest_path}", file=sys.stderr)
        return 1

    raw_dir = RAW_ROOT / region
    raw_dir.mkdir(parents=True, exist_ok=True)
    legacy_dir = RAW_ROOT  # for existing EU downloads

    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    target_keys = subset_keys if subset_keys else list(manifest.keys())
    unknown = [k for k in target_keys if k not in manifest]
    if unknown:
        print(f"[{region}] Unknown keys: {unknown}", file=sys.stderr)
        return 1

    title_to_info: dict[str, dict] = {}
    unique_titles = list({manifest[k]["wikimedia_file"] for k in target_keys})
    for i in range(0, len(unique_titles), 50):
        batch = unique_titles[i : i + 50]
        print(f"[{region}] Querying metadata batch {i // 50 + 1} ({len(batch)} titles)...", flush=True)
        data = api_query({
            "action": "query",
            "titles": "|".join(batch),
            "prop": "imageinfo",
            "iiprop": "url|size|extmetadata",
            "iiurlwidth": str(THUMB_WIDTH),
        })
        norm_map = {n["to"]: n["from"] for n in data.get("query", {}).get("normalized", [])}
        pages = data.get("query", {}).get("pages", {})
        for page in pages.values():
            title = page.get("title", "")
            orig_title = norm_map.get(title, title)
            if "missing" in page or "imageinfo" not in page:
                print(f"  [{region}] MISSING: {title}", file=sys.stderr)
                continue
            ii = page["imageinfo"][0]
            meta = ii.get("extmetadata", {})
            lic = meta.get("LicenseShortName", {}).get("value", "Unknown")
            info = {
                "title": title,
                "source_url": ii.get("descriptionurl", ""),
                "svg_url": ii.get("url", ""),
                "thumb_url": ii.get("thumburl", ""),
                "license": lic,
                "width": ii.get("width", 0),
                "height": ii.get("height", 0),
            }
            title_to_info[title] = info
            title_to_info[orig_title] = info
        time.sleep(0.3)

    missing_keys = []
    non_pd_keys = []
    downloaded = 0
    skipped = 0

    for idx, key in enumerate(target_keys, 1):
        entry = manifest[key]
        wf = entry["wikimedia_file"]
        info = title_to_info.get(wf)
        if not info or not info["thumb_url"]:
            missing_keys.append((key, wf))
            continue

        entry["source_url"] = info["source_url"]
        entry["svg_url"] = info["svg_url"]
        entry["license"] = info["license"]

        lic_lower = info["license"].lower()
        if "public domain" not in lic_lower and "cc0" not in lic_lower and "pd-" not in lic_lower:
            non_pd_keys.append((key, info["license"], wf))

        dest = raw_dir / f"{key}.png"
        if not dest.exists() and region == "eu" and (legacy_dir / f"{key}.png").exists() and not force:
            dest = legacy_dir / f"{key}.png"

        if dest.exists() and not force and dest.read_bytes()[:8] == PNG_MAGIC:
            skipped += 1
            continue

        dest = raw_dir / f"{key}.png"
        print(f"[{region}] [{idx:2d}/{len(target_keys)}] Downloading {key} <- {wf} ({info['license']})", flush=True)
        download_png(info["thumb_url"], dest)
        downloaded += 1
        time.sleep(0.35)

    manifest_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    print(f"\n[{region}] Done! Downloaded: {downloaded}, Skipped (cached): {skipped}")
    if non_pd_keys:
        print(f"[{region}] Non-PD/CC0 licenses:")
        for k, lic, wf in non_pd_keys:
            print(f"  - {k}: {lic} ({wf})")
    if missing_keys:
        print(f"[{region}] MISSING files:", file=sys.stderr)
        for k, wf in missing_keys:
            print(f"  - {k}: {wf}", file=sys.stderr)
        return 2
    return 0


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--region", choices=["eu", "pl", "us"], default="eu")
    parser.add_argument("--all", action="store_true", help="Fetch all 3 regions (eu, pl, us)")
    parser.add_argument("--force", action="store_true", help="Re-download existing PNGs")
    parser.add_argument("keys", nargs="*", help="Optional subset of sign keys to fetch")
    args = parser.parse_args()

    if args.all:
        if args.keys:
            print("Cannot combine --all with subset keys", file=sys.stderr)
            return 1
        rc = 0
        for r in ["eu", "pl", "us"]:
            res = fetch_region(r, args.force, [])
            if res != 0:
                rc = res
        return rc

    return fetch_region(args.region, args.force, args.keys)


if __name__ == "__main__":
    raise SystemExit(main())
