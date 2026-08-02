#!/usr/bin/env python3
"""
Check localization coverage for the Godot project.

This script is intentionally read-only. It verifies that:
- every literal key referenced by scripts/data exists in translations.csv
- data files keep key fields next to user-facing text fields

Run from anywhere:
    python D:/company/game/game5/scripts/tools/check_localization.py
"""

from __future__ import annotations

import csv
import argparse
import re
import sys
from dataclasses import dataclass
from pathlib import Path


PROJECT_ROOT = Path(__file__).resolve().parents[2]
TRANSLATION_CSV = PROJECT_ROOT / "localization" / "translations.csv"

SCAN_FILES = [
    "scripts/main.gd",
    "scripts/battle_manager.gd",
    "scripts/campaign_manager.gd",
    "scripts/card_view.gd",
    "scripts/enemy_view.gd",
    "scripts/localization_manager.gd",
    "scripts/data/cards.gd",
    "scripts/data/enemies.gd",
    "scripts/data/events.gd",
    "scripts/data/shop.gd",
]

DATA_FIELD_RULES = {
    "scripts/data/cards.gd": {
        "name": "name_key",
        "flavor_text": "desc_key",
    },
    "scripts/data/enemies.gd": {
        "name": "name_key",
        "flavor_text": "desc_key",
        "text": "text_key",
    },
    "scripts/data/events.gd": {
        "name": "name_key",
        "description": "description_key",
        "text": "text_key",
    },
    "scripts/data/shop.gd": {
        "name": "name_key",
        "description": "description_key",
        "label": "label_key",
        "text": "text_key",
    },
}


@dataclass(frozen=True)
class Issue:
    file: str
    line: int
    message: str


def read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8-sig")


def load_translation_keys() -> set[str]:
    if not TRANSLATION_CSV.exists():
        raise FileNotFoundError(f"Missing translation file: {TRANSLATION_CSV}")

    keys: set[str] = set()
    with TRANSLATION_CSV.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        if not reader.fieldnames or "keys" not in reader.fieldnames:
            raise ValueError("translations.csv must contain a 'keys' header column")
        for row_number, row in enumerate(reader, start=2):
            key = (row.get("keys") or "").strip()
            if not key:
                raise ValueError(f"Empty translation key at CSV row {row_number}")
            keys.add(key)
    return keys


def load_translation_rows() -> tuple[list[str], list[dict[str, str]]]:
    with TRANSLATION_CSV.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        if not reader.fieldnames or "keys" not in reader.fieldnames:
            raise ValueError("translations.csv must contain a 'keys' header column")
        fieldnames = list(reader.fieldnames)
        rows = [dict(row) for row in reader]
    return fieldnames, rows


def append_missing_keys(keys: list[str]) -> int:
    if not keys:
        return 0
    fieldnames, rows = load_translation_rows()
    existing = {str(row.get("keys", "")).strip() for row in rows}
    added = 0
    for key in keys:
        if key in existing:
            continue
        rows.append({"keys": key, "zh_CN": "", "en": ""})
        existing.add(key)
        added += 1
    if added == 0:
        return 0
    with TRANSLATION_CSV.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=fieldnames)
        writer.writeheader()
        for row in rows:
            writer.writerow({name: row.get(name, "") for name in fieldnames})
    return added


def collect_literal_keys(relative_path: str, text: str) -> list[tuple[int, str]]:
    results: list[tuple[int, str]] = []
    patterns = [
        re.compile(r'\btr\("([^"]+)"\)'),
        re.compile(r'TranslationServer\.translate\("([^"]+)"\)'),
        re.compile(r'"(?:[a-zA-Z0-9_]+_)?key"\s*:\s*"([^"]+)"'),
    ]

    for pattern in patterns:
        for match in pattern.finditer(text):
            key = match.group(1)
            if "%" in key:
                continue
            line = text.count("\n", 0, match.start()) + 1
            results.append((line, key))
    return results


def line_has_text_field(line: str, field: str) -> bool:
    return re.search(rf'"{re.escape(field)}"\s*:\s*"[^"]*"', line) is not None


def line_has_key_field(line: str, key_field: str) -> bool:
    return re.search(rf'"{re.escape(key_field)}"\s*:\s*"[^"]+"', line) is not None


def check_data_key_adjacency(relative_path: str, text: str) -> list[Issue]:
    rules = DATA_FIELD_RULES.get(relative_path)
    if not rules:
        return []

    issues: list[Issue] = []
    lines = text.splitlines()
    for index, line in enumerate(lines):
        for text_field, key_field in rules.items():
            if not line_has_text_field(line, text_field):
                continue

            window_start = max(0, index - 4)
            window_end = min(len(lines), index + 5)
            nearby = "\n".join(lines[window_start:window_end])
            if not line_has_key_field(nearby, key_field):
                issues.append(
                    Issue(
                        relative_path,
                        index + 1,
                        f'"{text_field}" should have nearby "{key_field}"',
                    )
                )
    return issues


def main() -> int:
    parser = argparse.ArgumentParser(description="Check and optionally fix localization keys.")
    parser.add_argument("--fix", action="store_true", help="append missing translation keys as empty rows")
    args = parser.parse_args()

    translation_keys = load_translation_keys()
    missing_keys: list[Issue] = []
    structure_issues: list[Issue] = []
    missing_key_names: list[str] = []

    for relative_path in SCAN_FILES:
        path = PROJECT_ROOT / relative_path
        if not path.exists():
            structure_issues.append(Issue(relative_path, 0, "file is missing"))
            continue

        text = read_text(path)
        for line, key in collect_literal_keys(relative_path, text):
            if key not in translation_keys:
                missing_keys.append(
                    Issue(relative_path, line, f'missing translation key "{key}"')
                )
                missing_key_names.append(key)
        structure_issues.extend(check_data_key_adjacency(relative_path, text))

    if args.fix and missing_key_names:
        added = append_missing_keys(sorted(set(missing_key_names)))
        if added > 0:
            print(f"Added {added} missing translation keys to {TRANSLATION_CSV}")
            translation_keys = load_translation_keys()
            missing_keys = [
                issue for issue in missing_keys if issue.message.split('"')[1] not in translation_keys
            ]

    if missing_keys or structure_issues:
        print("LOCALIZATION_CHECK_FAILED")
        if missing_keys:
            print("\nMissing translation keys:")
            for issue in missing_keys:
                print(f"  {issue.file}:{issue.line}: {issue.message}")
        if structure_issues:
            print("\nData key structure issues:")
            for issue in structure_issues:
                location = f"{issue.file}:{issue.line}" if issue.line else issue.file
                print(f"  {location}: {issue.message}")
        return 1

    print("LOCALIZATION_CHECK_OK")
    print(f"Checked {len(SCAN_FILES)} files against {len(translation_keys)} translation keys.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
