"""Unit tests for the Indian AMC SEBI Monthly Portfolio Excel parser."""

from __future__ import annotations

import tempfile
import unittest
from pathlib import Path

import openpyxl

from amc_excel_parser import (
    extract_month_from_text,
    normalize_scheme_name,
    parse_amc_workbook,
    parse_amfi_nav_all,
    to_supabase_row,
)

SAMPLE_AMFI_NAV_ALL = """Open Ended Schemes(Equity Scheme - Flexi Cap Fund)

PPFAS Mutual Fund
122639;INF879O01027;-;Parag Parikh Flexi Cap Fund - Direct Plan - Growth;85.12;30-Nov-2026
122640;INF879O01019;-;Parag Parikh Flexi Cap Fund - Regular Plan - Growth;78.44;30-Nov-2026
"""


class AmcExcelParserTests(unittest.TestCase):
    def test_scheme_name_normalization_matches_dart(self) -> None:
        self.assertEqual(
            normalize_scheme_name("Parag Parikh Flexi Cap Fund - Direct Plan - Growth"),
            "parag parikh flexi cap fund",
        )
        self.assertEqual(
            normalize_scheme_name("HDFC Mid-Cap Opportunities Fund (Regular Plan) IDCW Payout"),
            "hdfc mid cap opportunities fund",
        )

    def test_extract_month_variants(self) -> None:
        self.assertEqual(extract_month_from_text("Portfolio as on 30-Nov-2026"), "2026-11")
        self.assertEqual(extract_month_from_text("Monthly Portfolio as on November 30, 2026"), "2026-11")
        self.assertEqual(extract_month_from_text("Statement as on 31/10/2026"), "2026-10")

    def test_parse_multi_sheet_sebi_workbook_with_percent_and_amfi_enrichment(self) -> None:
        amfi_catalog = parse_amfi_nav_all(SAMPLE_AMFI_NAV_ALL)

        with tempfile.TemporaryDirectory() as tmp:
            xlsx_path = Path(tmp) / "ppfas_nov_2026.xlsx"
            wb = openpyxl.Workbook()

            # Index sheet (must be skipped)
            ws_idx = wb.active
            ws_idx.title = "Index"
            ws_idx.append(["Scheme List"])

            # Scheme sheet matching real SEBI monthly disclosure layout
            ws = wb.create_sheet("PPFCF")
            ws.append(["Parag Parikh Flexi Cap Fund (An open ended dynamic equity scheme)"])
            ws.append(["Monthly Portfolio Statement as on November 30, 2026"])
            ws.append([])
            ws.append([
                "Name of the Instrument",
                "ISIN",
                "Industry / Rating",
                "Quantity",
                "Market/Fair Value (Rs. in Lacs)",
                "% to Net Assets",
            ])
            ws.append(["EQUITY & EQUITY RELATED"])
            ws.append(["HDFC Bank Ltd.", "INE040A01034", "Banks", 100000, 45000.0, 0.081])
            ws.append(["ICICI Bank Ltd.", "INE090A01021", "Banks", 80000, 32000.0, 0.052])
            ws.append(["Alphabet Inc. Class A", "US02079K3059", "Global Tech", 15000, 29000.0, 0.051])
            ws.append(["Sub Total", "", "", "", 106000.0, 0.184])
            ws.append(["DEBT INSTRUMENTS"])
            ws.append(["7.18% GOI 2033", "IN0020230085", "Sovereign", 50000, 5000.0, 0.040])
            ws.append(["TREPS", "", "", "", 12000.0, 0.110])

            # Format weight column as Excel percentages (0.081 -> 8.10%)
            for row_idx in range(6, 13):
                ws.cell(row=row_idx, column=6).number_format = "0.00%"

            wb.save(xlsx_path)

            snapshots = parse_amc_workbook(
                xlsx_path,
                default_amc_name="PPFAS Mutual Fund",
                amfi_catalog=amfi_catalog,
                source_url="https://example.invalid/ppfas_nov_2026.xlsx",
            )

            self.assertEqual(len(snapshots), 1)
            snap = snapshots[0]
            self.assertEqual(snap["schemeCodeOrId"], "122639")
            self.assertEqual(snap["schemeName"], "Parag Parikh Flexi Cap Fund")
            self.assertEqual(snap["amcName"], "PPFAS Mutual Fund")
            self.assertEqual(snap["category"], "Flexi Cap Fund")
            self.assertEqual(snap["asOfMonth"], "2026-11")
            self.assertEqual(snap["schemeIsins"], ["INF879O01019", "INF879O01027"])
            self.assertEqual(len(snap["holdings"]), 3)
            self.assertAlmostEqual(snap["holdings"][0]["weightPct"], 8.1, places=3)
            self.assertAlmostEqual(snap["holdings"][2]["weightPct"], 5.1, places=3)
            self.assertAlmostEqual(snap["equityPct"], 18.4, places=2)

            # Verify Supabase row formatting
            row = to_supabase_row(snap)
            self.assertEqual(row["normalized_scheme_name"], "parag parikh flexi cap fund")
            self.assertEqual(row["as_of_month"], "2026-11")
            self.assertEqual(row["holdings_count"], 3)
            self.assertEqual(row["scheme_isins"], ["INF879O01019", "INF879O01027"])


if __name__ == "__main__":
    unittest.main()
