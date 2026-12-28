"""Universal SEBI Monthly Mutual Fund Portfolio Excel (.xlsx) parser.

Converts Indian AMC monthly portfolio disclosure Excel workbooks into the exact
`SchemePortfolioSnapshot` JSON schema consumed by `mfcompare.aananya.in` and
stored in Supabase `public.mf_scheme_portfolios`.
"""

from __future__ import annotations

import datetime as dt
import re
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Dict, Iterable, List, Optional, Tuple

import openpyxl

# Matches Dart's `SchemeNameNormalizer` suffix patterns verbatim.
_SUFFIX_PATTERNS = [
    re.compile(
        r"\b(payout|reinvestment)\s+of\s+income\s+distribution\s+cum\s+capital\s+withdrawal\b",
        re.IGNORECASE,
    ),
    re.compile(
        r"\bincome\s+distribution\s+cum\s+capital\s+withdrawal\b",
        re.IGNORECASE,
    ),
    re.compile(r"\bdirect\s+plan\b", re.IGNORECASE),
    re.compile(r"\bregular\s+plan\b", re.IGNORECASE),
    re.compile(r"\bretail\s+plan\b", re.IGNORECASE),
    re.compile(r"\binstitutional\s+plan\b", re.IGNORECASE),
    re.compile(r"\bgrowth\s+(option|plan)\b", re.IGNORECASE),
    re.compile(r"\bidcw\s+(payout|reinvestment|option|plan)\b", re.IGNORECASE),
    re.compile(
        r"\bdividend\s+(payout|reinvestment|option|plan)\b", re.IGNORECASE
    ),
    re.compile(r"\bbonus\s+(option|plan)\b", re.IGNORECASE),
    re.compile(
        r"\b(direct|regular|growth|idcw|dividend|payout|reinvestment|bonus)\b",
        re.IGNORECASE,
    ),
    re.compile(r"\b(option|plan)\b", re.IGNORECASE),
]

_ISIN_RE = re.compile(r"^[A-Z]{2}[A-Z0-9]{9}[0-9]$")
# Indian domestic equity ISINs start with INE; global equity ISINs start with US/GB/etc.
# Exclude Indian G-Secs/T-Bills (IN00...) and MF units/ETFs (INF...).
_NON_EQUITY_ISIN_PREFIXES = ("IN00", "INF")

_MONTH_MAP = {
    "jan": 1,
    "january": 1,
    "feb": 2,
    "february": 2,
    "mar": 3,
    "march": 3,
    "apr": 4,
    "april": 4,
    "may": 5,
    "jun": 6,
    "june": 6,
    "jul": 7,
    "july": 7,
    "aug": 8,
    "august": 8,
    "sep": 9,
    "sept": 9,
    "september": 9,
    "oct": 10,
    "october": 10,
    "nov": 11,
    "november": 11,
    "dec": 12,
    "december": 12,
}

_SKIP_SHEET_KEYWORDS = (
    "index",
    "summary",
    "contents",
    "cover",
    "disclaimer",
    "notes",
    "glossary",
    "riskometer",
)

_SUBTOTAL_KEYWORDS = (
    "sub total",
    "subtotal",
    "grand total",
    "total",
    "net receivables",
    "net current assets",
    "cash & cash",
    "cash and cash",
    "treps",
    "reverse repo",
    "tri-party repo",
)

_NON_EQUITY_SECTION_KEYWORDS = (
    "debt instruments",
    "money market",
    "government securities",
    "corporate debt",
    "commercial paper",
    "certificate of deposit",
    "derivatives",
    "futures",
    "options",
    "mutual fund units",
    "reits",
    "invits",
    "reverse repo",
    "treps",
    "net receivables",
    "cash & cash",
)

_EQUITY_SECTION_KEYWORDS = (
    "equity & equity related",
    "equity and equity related",
    "listed / awaiting listing",
    "foreign equity",
    "international equity",
    "overseas equity",
    "american depository receipts",
    "global depository receipts",
)


def normalize_scheme_name(raw_name: str) -> str:
    """Normalizes a mutual fund scheme name identically to Dart SchemeNameNormalizer."""
    value = raw_name.strip().lower()
    if not value:
        return ""
    value = re.sub(r"[\(\)\[\]\{\}\-–—/,|:]", " ", value)
    for pattern in _SUFFIX_PATTERNS:
        value = pattern.sub(" ", value)
    value = re.sub(r"\s+", " ", value).strip()
    return value


def derive_ticker_from_name(company_name: str, isin: str) -> str:
    """Fallback clean uppercase symbol when AMC Excel omits a ticker column."""
    cleaned = re.sub(
        r"\b(limited|ltd|india|ind|industries|corporation|corp|company|co|inc|plc|class\s+[a-z])\b",
        "",
        company_name,
        flags=re.IGNORECASE,
    )
    tokens = re.findall(r"[A-Za-z0-9]+", cleaned.upper())
    if tokens:
        joined = "".join(tokens[:2])[:12]
        if len(joined) >= 2:
            return joined
    return isin[-6:] if len(isin) >= 6 else isin


def is_equity_isin(isin: str) -> bool:
    code = isin.strip().upper()
    if not _ISIN_RE.match(code):
        return False
    return not code.startswith(_NON_EQUITY_ISIN_PREFIXES)


def extract_month_from_text(text: str) -> Optional[str]:
    """Extracts YYYY-MM from Indian AMC disclosure banners like '30-Nov-2026' or 'November 30, 2026'."""
    if not text:
        return None

    # Pattern 1: YYYY-MM or YYYY/MM
    m = re.search(r"\b(20\d{2})[-/](0[1-9]|1[0-2])\b", text)
    if m:
        return f"{m.group(1)}-{m.group(2)}"

    # Pattern 2: DD-Mon-YYYY or DD Mon YYYY (e.g. 30-Nov-2026, 31 October 2026)
    m = re.search(
        r"\b\d{1,2}[\s\-/]+([A-Za-z]{3,9})[\s\-/,]+(20\d{2})\b", text
    )
    if m:
        month_num = _MONTH_MAP.get(m.group(1).lower())
        if month_num:
            return f"{m.group(2)}-{month_num:02d}"

    # Pattern 3: Month DD, YYYY (e.g. November 30, 2026)
    m = re.search(
        r"\b([A-Za-z]{3,9})\s+\d{1,2},?\s+(20\d{2})\b", text
    )
    if m:
        month_num = _MONTH_MAP.get(m.group(1).lower())
        if month_num:
            return f"{m.group(2)}-{month_num:02d}"

    # Pattern 4: DD/MM/YYYY or DD-MM-YYYY
    m = re.search(r"\b\d{1,2}[-/](0[1-9]|1[0-2])[-/](20\d{2})\b", text)
    if m:
        return f"{m.group(2)}-{m.group(1)}"

    return None


@dataclass
class AmfiSchemeMeta:
    scheme_code: str
    scheme_name: str
    normalized_name: str
    amc_name: str
    category: str
    scheme_isins: List[str] = field(default_factory=list)


def parse_amfi_nav_all(nav_all_text: str) -> Dict[str, AmfiSchemeMeta]:
    """Parses AMFI NAVAll.txt into a map keyed by normalized scheme name."""
    catalog: Dict[str, AmfiSchemeMeta] = {}
    current_amc = ""
    current_category = "Equity"

    for raw_line in nav_all_text.splitlines():
        line = raw_line.strip()
        if not line:
            continue

        if ";" not in line:
            if line.lower().startswith("open ended schemes") or line.lower().startswith(
                "close ended schemes"
            ):
                # e.g. "Open Ended Schemes(Equity Scheme - Flexi Cap Fund)"
                cat_match = re.search(r"\((?:[^-]+-\s*)?([^)]+)\)", line)
                if cat_match:
                    current_category = cat_match.group(1).strip()
            elif "mutual fund" in line.lower() or "asset management" in line.lower():
                current_amc = line
            continue

        parts = [p.strip() for p in line.split(";")]
        if len(parts) < 4 or not parts[0].isdigit():
            continue

        scheme_code, isin_1, isin_2, scheme_name = (
            parts[0],
            parts[1],
            parts[2],
            parts[3],
        )
        norm = normalize_scheme_name(scheme_name)
        if not norm:
            continue

        isins = [
            code.upper()
            for code in (isin_1, isin_2)
            if code and code != "-" and _ISIN_RE.match(code.upper())
        ]

        existing = catalog.get(norm)
        if existing is None:
            # Prefer a clean base display name (strip trailing plan suffix)
            base_display = re.sub(
                r"\s*[-–—]\s*(direct|regular|growth|idcw|dividend).*$",
                "",
                scheme_name,
                flags=re.IGNORECASE,
            ).strip()
            catalog[norm] = AmfiSchemeMeta(
                scheme_code=scheme_code,
                scheme_name=base_display or scheme_name,
                normalized_name=norm,
                amc_name=current_amc or "Unknown AMC",
                category=current_category or "Equity",
                scheme_isins=sorted(set(isins)),
            )
        else:
            merged = sorted(set(existing.scheme_isins).union(isins))
            existing.scheme_isins = merged
            # Prefer Direct Growth code as canonical scheme_code when encountered
            if "direct" in scheme_name.lower() and "growth" in scheme_name.lower():
                existing.scheme_code = scheme_code

    return catalog


def _parse_float(value: Any) -> Optional[float]:
    if value is None:
        return None
    if isinstance(value, (int, float)):
        return float(value)
    text = str(value).strip().replace("%", "").replace(",", "")
    if not text or text in ("-", "--", "nil", "n/a", "na", "$", "#"):
        return None
    try:
        return float(text)
    except ValueError:
        return None


def _find_header_row(
    rows: List[Tuple[Any, ...]]
) -> Optional[Tuple[int, Dict[str, int]]]:
    """Locates the SEBI holdings table header row and maps column indices."""
    for row_idx, row in enumerate(rows[:40]):
        col_map: Dict[str, int] = {}
        for col_idx, cell in enumerate(row):
            if cell is None:
                continue
            label = re.sub(r"\s+", " ", str(cell).strip().lower())
            if not label:
                continue
            if label == "isin" or "isin" in label:
                col_map.setdefault("isin", col_idx)
            elif any(
                k in label
                for k in (
                    "name of the instrument",
                    "name of instrument",
                    "instrument name",
                    "company",
                    "issuer",
                    "security name",
                    "scrip",
                )
            ):
                col_map.setdefault("company", col_idx)
            elif any(k in label for k in ("industry", "sector", "rating")):
                col_map.setdefault("sector", col_idx)
            elif any(
                k in label
                for k in (
                    "% to net assets",
                    "% to nav",
                    "% of net assets",
                    "% of nav",
                    "weight",
                    "% to aum",
                    "net assets (%)",
                )
            ):
                col_map.setdefault("weight", col_idx)
            elif any(k in label for k in ("market", "fair value", "value (rs")):
                col_map.setdefault("market_value", col_idx)
            elif label in ("ticker", "symbol", "nse symbol"):
                col_map.setdefault("ticker", col_idx)

        if "isin" in col_map and "weight" in col_map and "company" in col_map:
            return row_idx, col_map

    return None


def _detect_scheme_title_and_month(
    sheet_name: str, rows: List[Tuple[Any, ...]], header_row_idx: int
) -> Tuple[str, Optional[str]]:
    detected_month: Optional[str] = None
    candidate_titles: List[str] = []

    for row in rows[:header_row_idx]:
        for cell in row:
            if cell is None:
                continue
            if isinstance(cell, (dt.date, dt.datetime)):
                detected_month = detected_month or f"{cell.year:04d}-{cell.month:02d}"
                continue
            text = re.sub(r"\s+", " ", str(cell).strip())
            if not text:
                continue
            if detected_month is None:
                detected_month = extract_month_from_text(text)

            lower = text.lower()
            if (
                any(k in lower for k in ("fund", "scheme", "etf", "index"))
                and not lower.startswith("monthly portfolio")
                and not lower.startswith("portfolio statement")
                and len(text) <= 140
            ):
                # Strip trailing "(An open ended ...)" SEBI subtitle if present
                cleaned = re.split(r"\(\s*an\s+open[\s\-]ended", text, flags=re.IGNORECASE)[0]
                cleaned = re.sub(
                    r"^(monthly\s+portfolio\s+statement\s+(of|for)\s+|portfolio\s+of\s+)",
                    "",
                    cleaned,
                    flags=re.IGNORECASE,
                ).strip(" :-–—")
                if cleaned:
                    candidate_titles.append(cleaned)

    title = candidate_titles[0] if candidate_titles else sheet_name.strip()
    return title, detected_month


def parse_amc_workbook(
    xlsx_path: Path,
    *,
    default_amc_name: str = "Unknown AMC",
    default_as_of_month: Optional[str] = None,
    amfi_catalog: Optional[Dict[str, AmfiSchemeMeta]] = None,
    source_url: Optional[str] = None,
    min_equity_holdings: int = 3,
) -> List[Dict[str, Any]]:
    """Parses all equity mutual fund sheets in an AMC SEBI monthly `.xlsx` file."""
    wb = openpyxl.load_workbook(xlsx_path, data_only=True, read_only=False)
    snapshots: List[Dict[str, Any]] = []

    try:
        for sheet in wb.worksheets:
            sheet_lower = sheet.title.strip().lower()
            if any(skip in sheet_lower for skip in _SKIP_SHEET_KEYWORDS):
                continue

            raw_rows = list(sheet.iter_rows(values_only=True))
            if len(raw_rows) < 5:
                continue

            header_info = _find_header_row(raw_rows)
            if header_info is None:
                continue
            header_idx, col_map = header_info

            raw_title, detected_month = _detect_scheme_title_and_month(
                sheet.title, raw_rows, header_idx
            )
            as_of_month = detected_month or default_as_of_month or dt.date.today().strftime("%Y-%m")
            normalized_name = normalize_scheme_name(raw_title)
            if not normalized_name:
                continue

            # Scan rows below header, tracking equity vs debt sections.
            in_non_equity_section = False
            raw_equity_rows: List[Tuple[str, str, str, Optional[str], float, Optional[float], bool]] = []

            for row_offset, row in enumerate(raw_rows[header_idx + 1 :], start=header_idx + 2):
                non_empty_text = " ".join(
                    str(c).strip() for c in row if c is not None and str(c).strip()
                )
                if not non_empty_text:
                    continue

                lower_line = non_empty_text.lower()
                isin_val = (
                    str(row[col_map["isin"]]).strip().upper()
                    if col_map["isin"] < len(row) and row[col_map["isin"]] is not None
                    else ""
                )

                # Detect section headers (rows without a valid ISIN)
                if not _ISIN_RE.match(isin_val):
                    if any(k in lower_line for k in _EQUITY_SECTION_KEYWORDS):
                        in_non_equity_section = False
                    elif any(k in lower_line for k in _NON_EQUITY_SECTION_KEYWORDS):
                        in_non_equity_section = True
                    continue

                if in_non_equity_section or not is_equity_isin(isin_val):
                    continue

                company_val = (
                    re.sub(r"\s+", " ", str(row[col_map["company"]]).strip())
                    if col_map["company"] < len(row) and row[col_map["company"]] is not None
                    else ""
                )
                if not company_val or any(k in company_val.lower() for k in _SUBTOTAL_KEYWORDS):
                    continue

                weight_cell = sheet.cell(row=row_offset, column=col_map["weight"] + 1)
                weight_val = _parse_float(weight_cell.value)
                if weight_val is None or weight_val <= 0:
                    continue

                is_percent_fmt = "%" in str(weight_cell.number_format or "")
                sector_val: Optional[str] = None
                if "sector" in col_map and col_map["sector"] < len(row):
                    raw_sector = row[col_map["sector"]]
                    if raw_sector is not None and str(raw_sector).strip():
                        sector_val = re.sub(r"\s+", " ", str(raw_sector).strip())

                ticker_val = ""
                if "ticker" in col_map and col_map["ticker"] < len(row):
                    raw_ticker = row[col_map["ticker"]]
                    if raw_ticker is not None and str(raw_ticker).strip():
                        ticker_val = str(raw_ticker).strip().upper()
                if not ticker_val:
                    ticker_val = derive_ticker_from_name(company_val, isin_val)

                market_val_inr: Optional[float] = None
                if "market_value" in col_map and col_map["market_value"] < len(row):
                    mv = _parse_float(row[col_map["market_value"]])
                    if mv is not None and mv > 0:
                        # SEBI disclosures report Market Value in Rs. Lakhs -> convert to INR
                        market_val_inr = round(mv * 100000.0, 2)

                raw_equity_rows.append(
                    (
                        isin_val,
                        ticker_val,
                        company_val,
                        sector_val,
                        weight_val,
                        market_val_inr,
                        is_percent_fmt,
                    )
                )

            if len(raw_equity_rows) < min_equity_holdings:
                continue

            # Determine if weights are fractional (0.081 -> 8.1%) or already percentage points (8.1)
            raw_sum = sum(r[4] for r in raw_equity_rows)
            raw_max = max(r[4] for r in raw_equity_rows)
            percent_formatted_ratio = sum(1 for r in raw_equity_rows if r[6]) / len(raw_equity_rows)
            scale_by_100 = (percent_formatted_ratio >= 0.5 and raw_sum <= 1.5) or (
                raw_sum <= 1.2 and raw_max <= 1.0
            )

            # Aggregate duplicate ISINs within the same sheet
            holdings_by_isin: Dict[str, Dict[str, Any]] = {}
            for isin_val, ticker_val, company_val, sector_val, w_raw, mv_inr, _ in raw_equity_rows:
                w_pct = round(w_raw * 100.0 if scale_by_100 else w_raw, 4)
                if w_pct <= 0 or w_pct > 100.0:
                    continue
                if isin_val in holdings_by_isin:
                    holdings_by_isin[isin_val]["weightPct"] = round(
                        holdings_by_isin[isin_val]["weightPct"] + w_pct, 4
                    )
                    if mv_inr is not None:
                        prev_mv = holdings_by_isin[isin_val].get("marketValueInr") or 0.0
                        holdings_by_isin[isin_val]["marketValueInr"] = round(prev_mv + mv_inr, 2)
                else:
                    item: Dict[str, Any] = {
                        "isin": isin_val,
                        "ticker": ticker_val,
                        "companyName": company_val,
                        "weightPct": w_pct,
                        "isEquity": True,
                    }
                    if sector_val:
                        item["sector"] = sector_val
                    if mv_inr is not None:
                        item["marketValueInr"] = mv_inr
                    holdings_by_isin[isin_val] = item

            holdings = sorted(
                holdings_by_isin.values(),
                key=lambda h: h["weightPct"],
                reverse=True,
            )
            if len(holdings) < min_equity_holdings:
                continue

            equity_pct = round(min(100.0, sum(h["weightPct"] for h in holdings)), 2)
            cash_or_debt_pct = round(max(0.0, 100.0 - equity_pct), 2)

            # Enrich with AMFI Scheme Master when available
            amfi_meta = amfi_catalog.get(normalized_name) if amfi_catalog else None
            scheme_code = (
                amfi_meta.scheme_code
                if amfi_meta
                else re.sub(r"[^a-z0-9]+", "_", normalized_name).strip("_")
            )
            display_name = amfi_meta.scheme_name if amfi_meta else raw_title
            amc_name = (
                amfi_meta.amc_name
                if amfi_meta and amfi_meta.amc_name != "Unknown AMC"
                else default_amc_name
            )
            category = amfi_meta.category if amfi_meta else "Equity"
            scheme_isins = amfi_meta.scheme_isins if amfi_meta else []

            snapshots.append(
                {
                    "schemeCodeOrId": scheme_code,
                    "schemeName": display_name,
                    "normalizedSchemeName": normalized_name,
                    "amcName": amc_name,
                    "category": category,
                    "asOfMonth": as_of_month,
                    "equityPct": equity_pct,
                    "cashOrDebtPct": cash_or_debt_pct,
                    "schemeIsins": scheme_isins,
                    "holdings": holdings,
                    "sourceUrl": source_url,
                }
            )
    finally:
        wb.close()

    return snapshots


def to_supabase_row(snapshot: Dict[str, Any]) -> Dict[str, Any]:
    """Maps a SchemePortfolioSnapshot dict to a `public.mf_scheme_portfolios` row."""
    scheme_name = str(snapshot["schemeName"]).strip()
    norm = snapshot.get("normalizedSchemeName") or normalize_scheme_name(scheme_name)
    holdings = snapshot.get("holdings") or []
    return {
        "normalized_scheme_name": norm,
        "as_of_month": str(snapshot["asOfMonth"]).strip(),
        "scheme_code_or_id": str(snapshot["schemeCodeOrId"]).strip(),
        "scheme_name": scheme_name,
        "amc_name": str(snapshot.get("amcName") or "Unknown AMC").strip(),
        "category": str(snapshot.get("category") or "Equity").strip(),
        "equity_pct": float(snapshot.get("equityPct") or 0.0),
        "cash_or_debt_pct": float(snapshot.get("cashOrDebtPct") or 0.0),
        "scheme_isins": list(snapshot.get("schemeIsins") or []),
        "holdings_json": holdings,
        "holdings_count": len(holdings),
        "source_url": snapshot.get("sourceUrl"),
    }


def batch_iterable(items: List[Any], size: int) -> Iterable[List[Any]]:
    for i in range(0, len(items), size):
        yield items[i : i + size]
