"""CLI pipeline to ingest Indian Mutual Fund SEBI monthly Excel disclosures
(or seed JSON) into Supabase `public.mf_scheme_portfolios`.

Examples:
  # 1. Seed Supabase immediately from bundled sample dataset
  python scripts/mf_ingestion/ingest_mf_holdings.py \
      --seed-sample assets/sample_mf_holdings.json --upsert-supabase

  # 2. Parse a local folder of downloaded AMC monthly .xlsx disclosures (dry run)
  python scripts/mf_ingestion/ingest_mf_holdings.py \
      --excel-dir ./amc_excels --as-of-month 2026-11 --dry-run

  # 3. Parse + enrich with AMFI NAVAll.txt + upsert directly into Supabase
  python scripts/mf_ingestion/ingest_mf_holdings.py \
      --excel-dir ./amc_excels --upsert-supabase

  # 4. Download monthly AMC .xlsx files from a manifest JSON and upsert
  python scripts/mf_ingestion/ingest_mf_holdings.py \
      --manifest scripts/mf_ingestion/amc_sources.json --upsert-supabase

Required env vars for `--upsert-supabase`:
  SUPABASE_URL              (e.g. https://<project>.supabase.co)
  SUPABASE_SERVICE_ROLE_KEY (service_role secret — NEVER commit or put in Flutter)
"""

from __future__ import annotations

import argparse
import json
import os
import sys
import tempfile
import urllib.error
import urllib.request
from pathlib import Path
from typing import Any, Dict, List, Optional

from amc_excel_parser import (
    AmfiSchemeMeta,
    batch_iterable,
    parse_amc_workbook,
    parse_amfi_nav_all,
    to_supabase_row,
)

AMFI_NAV_ALL_URL = "https://www.amfiindia.com/spages/NAVAll.txt"
USER_AGENT = "aananya-mfcompare-ingestor/1.0 (+https://mfcompare.aananya.in)"


def _http_get_bytes(url: str, timeout: int = 45) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return resp.read()


def fetch_amfi_catalog() -> Dict[str, AmfiSchemeMeta]:
    print(f"Downloading AMFI master scheme list from {AMFI_NAV_ALL_URL} ...")
    raw = _http_get_bytes(AMFI_NAV_ALL_URL, timeout=60).decode("utf-8", errors="ignore")
    catalog = parse_amfi_nav_all(raw)
    print(f"Loaded {len(catalog)} normalized Indian MF scheme templates from AMFI.")
    return catalog


def upsert_rows_to_supabase(
    rows: List[Dict[str, Any]],
    *,
    supabase_url: str,
    service_role_key: str,
    batch_size: int = 25,
) -> int:
    endpoint = (
        f"{supabase_url.rstrip('/')}/rest/v1/mf_scheme_portfolios"
        "?on_conflict=normalized_scheme_name,as_of_month"
    )
    headers = {
        "apikey": service_role_key,
        "Authorization": f"Bearer {service_role_key}",
        "Content-Type": "application/json",
        "Prefer": "resolution=merge-duplicates,return=minimal",
    }

    total_upserted = 0
    for chunk in batch_iterable(rows, batch_size):
        payload = json.dumps(chunk).encode("utf-8")
        req = urllib.request.Request(
            endpoint, data=payload, headers=headers, method="POST"
        )
        try:
            with urllib.request.urlopen(req, timeout=45) as resp:
                if resp.status not in (200, 201, 204):
                    raise RuntimeError(f"Unexpected HTTP {resp.status}")
                total_upserted += len(chunk)
        except urllib.error.HTTPError as exc:
            body = exc.read().decode("utf-8", errors="replace")
            raise RuntimeError(
                f"Supabase upsert failed (HTTP {exc.code}): {body}"
            ) from exc

    return total_upserted


def load_seed_snapshots(seed_path: Path) -> List[Dict[str, Any]]:
    data = json.loads(seed_path.read_text(encoding="utf-8"))
    if isinstance(data, dict) and isinstance(data.get("schemes"), list):
        return data["schemes"]
    if isinstance(data, list):
        return data
    raise ValueError(f"Unsupported seed JSON shape in {seed_path}")


def ingest_from_manifest(
    manifest_path: Path,
    *,
    as_of_month: Optional[str],
    amfi_catalog: Optional[Dict[str, AmfiSchemeMeta]],
) -> List[Dict[str, Any]]:
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    sources = manifest.get("sources", [])
    snapshots: List[Dict[str, Any]] = []

    with tempfile.TemporaryDirectory(prefix="mf_amc_") as tmp_dir:
        tmp_root = Path(tmp_dir)
        for idx, entry in enumerate(sources):
            amc_name = str(entry.get("amcName") or "Unknown AMC")
            url = str(entry.get("excelUrl") or "").strip()
            entry_month = entry.get("asOfMonth") or as_of_month
            if not url:
                print(f"  [skip] {amc_name}: excelUrl is empty")
                continue

            print(f"Downloading {amc_name} disclosure: {url}")
            try:
                content = _http_get_bytes(url, timeout=60)
                local_file = tmp_root / f"amc_{idx}.xlsx"
                local_file.write_bytes(content)
                parsed = parse_amc_workbook(
                    local_file,
                    default_amc_name=amc_name,
                    default_as_of_month=entry_month,
                    amfi_catalog=amfi_catalog,
                    source_url=url,
                )
                print(f"  -> Parsed {len(parsed)} equity scheme(s) from {amc_name}")
                snapshots.extend(parsed)
            except Exception as exc:  # noqa: BLE001
                print(f"  [warn] Failed to ingest {amc_name}: {exc}", file=sys.stderr)

    return snapshots


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Parse Indian AMC monthly SEBI portfolio .xlsx files and upsert to Supabase."
    )
    parser.add_argument("--seed-sample", type=Path, help="Path to sample_mf_holdings.json to seed.")
    parser.add_argument("--excel-file", type=Path, help="Single AMC monthly portfolio .xlsx file.")
    parser.add_argument("--excel-dir", type=Path, help="Directory containing AMC monthly .xlsx files.")
    parser.add_argument("--manifest", type=Path, help="JSON manifest listing AMC monthly .xlsx URLs.")
    parser.add_argument("--amc-name", default="Unknown AMC", help="Default AMC name for --excel-file.")
    parser.add_argument("--as-of-month", help="Fallback disclosure month in YYYY-MM format.")
    parser.add_argument(
        "--skip-amfi",
        action="store_true",
        help="Skip downloading AMFI NAVAll.txt (offline mode).",
    )
    parser.add_argument("--output-json", type=Path, help="Optional path to write merged JSON catalog.")
    parser.add_argument(
        "--upsert-supabase",
        action="store_true",
        help="Upsert parsed rows into Supabase using SUPABASE_URL & SUPABASE_SERVICE_ROLE_KEY.",
    )
    parser.add_argument("--dry-run", action="store_true", help="Print summary without uploading.")
    args = parser.parse_args()

    if not any([args.seed_sample, args.excel_file, args.excel_dir, args.manifest]):
        parser.error("Provide at least one of --seed-sample, --excel-file, --excel-dir, or --manifest.")

    amfi_catalog: Optional[Dict[str, AmfiSchemeMeta]] = None
    if not args.skip_amfi and any([args.excel_file, args.excel_dir, args.manifest]):
        try:
            amfi_catalog = fetch_amfi_catalog()
        except Exception as exc:  # noqa: BLE001
            print(f"[warn] AMFI NAVAll.txt fetch failed ({exc}); continuing offline.", file=sys.stderr)

    snapshots: List[Dict[str, Any]] = []

    if args.seed_sample:
        seeded = load_seed_snapshots(args.seed_sample)
        print(f"Loaded {len(seeded)} scheme(s) from seed file {args.seed_sample}.")
        snapshots.extend(seeded)

    if args.excel_file:
        parsed = parse_amc_workbook(
            args.excel_file,
            default_amc_name=args.amc_name,
            default_as_of_month=args.as_of_month,
            amfi_catalog=amfi_catalog,
        )
        print(f"Parsed {len(parsed)} equity scheme(s) from {args.excel_file.name}.")
        snapshots.extend(parsed)

    if args.excel_dir:
        for xlsx in sorted(args.excel_dir.glob("*.xlsx")):
            amc_guess = xlsx.stem.replace("_", " ").replace("-", " ").strip()
            parsed = parse_amc_workbook(
                xlsx,
                default_amc_name=amc_guess or args.amc_name,
                default_as_of_month=args.as_of_month,
                amfi_catalog=amfi_catalog,
            )
            print(f"Parsed {len(parsed)} equity scheme(s) from {xlsx.name}.")
            snapshots.extend(parsed)

    if args.manifest:
        snapshots.extend(
            ingest_from_manifest(
                args.manifest,
                as_of_month=args.as_of_month,
                amfi_catalog=amfi_catalog,
            )
        )

    # Deduplicate by (normalized_scheme_name, as_of_month)
    deduped_rows: Dict[tuple[str, str], Dict[str, Any]] = {}
    for snap in snapshots:
        row = to_supabase_row(snap)
        deduped_rows[(row["normalized_scheme_name"], row["as_of_month"])] = row

    rows = list(deduped_rows.values())
    print(f"\nTotal unique scheme snapshots prepared: {len(rows)}")
    for row in rows[:20]:
        print(
            f"  - {row['scheme_name']} ({row['amc_name']}, {row['as_of_month']}): "
            f"{row['holdings_count']} equity scrips, {row['equity_pct']}% equity"
        )
    if len(rows) > 20:
        print(f"  ... and {len(rows) - 20} more scheme(s).")

    if args.output_json:
        args.output_json.parent.mkdir(parents=True, exist_ok=True)
        args.output_json.write_text(
            json.dumps({"schemes": snapshots}, indent=2), encoding="utf-8"
        )
        print(f"Wrote JSON output to {args.output_json}")

    if args.upsert_supabase and not args.dry_run:
        supabase_url = os.environ.get("SUPABASE_URL", "").strip()
        service_key = os.environ.get("SUPABASE_SERVICE_ROLE_KEY", "").strip()
        if not supabase_url or not service_key:
            print(
                "Error: SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY env vars are required for --upsert-supabase.",
                file=sys.stderr,
            )
            return 2

        upserted = upsert_rows_to_supabase(
            rows,
            supabase_url=supabase_url,
            service_role_key=service_key,
        )
        print(f"Successfully upserted {upserted} scheme snapshot(s) into Supabase.")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
