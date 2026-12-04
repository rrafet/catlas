#!/usr/bin/env python3
"""Seed Firestore with the on-campus cats from the SUVOA spreadsheet,
plus the sample feeding stations and health reports.

Usage:
    python3 tool/import_data.py [path/to/cattrack_database.xlsx] [--dry-run]

Every document is written with PATCH and a stable ID, so running the script
again updates the same documents instead of creating duplicates. For cats only
the spreadsheet fields are written, so sightings logged in the app are kept.
"""
import json
import re
import sys
import urllib.error
import urllib.parse
import urllib.request
import zipfile
import xml.etree.ElementTree as ET
from datetime import datetime, timedelta, timezone

PROJECT = "catlas-cs310"
BASE_URL = (
    f"https://firestore.googleapis.com/v1/projects/{PROJECT}"
    "/databases/(default)/documents"
)
PHOTO_URL = (
    "https://raw.githubusercontent.com/rrafet/catlas/main/docs/images/cats/{}"
)
SHEET_NAME = "Sabancı Cats"
NS = "{http://schemas.openxmlformats.org/spreadsheetml/2006/main}"
REL_NS = "{http://schemas.openxmlformats.org/officeDocument/2006/relationships}"

CAT_FIELDS = ["name", "zone", "coat", "description", "tags", "photoUrl"]

# (id, name, area, x, y, hours since food, hours since water)
STATIONS = [
    ("ST-001", "A6 Entrance", "Dorms", 0.12, 0.76, 22, 9),
    ("ST-002", "FASS Steps", "FASS", 0.86, 0.66, 18, 20),
    ("ST-003", "FENS Entrance", "FENS", 0.78, 0.42, 14, 6),
    ("ST-004", "Dorm A Courtyard", "Dorms", 0.30, 0.88, 7, 3),
    ("ST-005", "University Center Entrance", "UC", 0.55, 0.25, 0, 0),
]

# (id, cat name or None, summary, description, place, hours ago)
REPORTS = [
    (
        "RP-001",
        "Ebru",
        "Limping",
        "Limping a little on her front left leg, still eating fine.",
        "A6",
        3,
    ),
    (
        "RP-002",
        None,
        "Eye infection",
        "Grey tabby with a watery eye, seems a bit weak.",
        "Dorm A Courtyard",
        26,
    ),
]


def column_index(ref):
    letters = re.match(r"[A-Z]+", ref).group()
    index = 0
    for letter in letters:
        index = index * 26 + ord(letter) - ord("A") + 1
    return index - 1


def cell_text(cell, strings):
    kind = cell.get("t")
    if kind == "inlineStr":
        return "".join(t.text or "" for t in cell.iter(NS + "t"))
    value = cell.find(NS + "v")
    if value is None or value.text is None:
        return ""
    if kind == "s":
        return strings[int(value.text)]
    return value.text


def read_rows(path):
    with zipfile.ZipFile(path) as z:
        strings = []
        if "xl/sharedStrings.xml" in z.namelist():
            root = ET.fromstring(z.read("xl/sharedStrings.xml"))
            for item in root.findall(NS + "si"):
                strings.append("".join(t.text or "" for t in item.iter(NS + "t")))

        workbook = ET.fromstring(z.read("xl/workbook.xml"))
        rels = ET.fromstring(z.read("xl/_rels/workbook.xml.rels"))
        targets = {r.get("Id"): r.get("Target") for r in rels}
        sheet_path = None
        for sheet in workbook.iter(NS + "sheet"):
            if sheet.get("name") == SHEET_NAME:
                target = targets[sheet.get(REL_NS + "id")].lstrip("/")
                sheet_path = target if target.startswith("xl/") else "xl/" + target
        if sheet_path is None:
            sys.exit(f'Sheet "{SHEET_NAME}" was not found.')

        sheet = ET.fromstring(z.read(sheet_path))
        rows = []
        for row in sheet.iter(NS + "row"):
            values = {}
            for cell in row.findall(NS + "c"):
                values[column_index(cell.get("r"))] = cell_text(cell, strings).strip()
            rows.append(values)

    header = {name: index for index, name in rows[0].items() if name}
    return [
        {name: row.get(index, "") for name, index in header.items()}
        for row in rows[1:]
    ]


def load_cats(path):
    cats = {}
    for row in read_rows(path):
        if row["Status"] != "On Campus" or not row["ID"]:
            continue
        photo = row["Photo File"]
        cats[row["ID"]] = {
            "name": " ".join(row["Name"].split()),
            "zone": row["Zone 1"],
            "coat": row["Coat"],
            "description": row["Notes"],
            "tags": [row[c] for c in ("Tag 1", "Tag 2", "Tag 3") if row[c]],
            "photoUrl": PHOTO_URL.format(photo) if photo else "",
        }
    return cats


def timestamp(hours_ago):
    time = datetime.now(timezone.utc) - timedelta(hours=hours_ago)
    return time.strftime("%Y-%m-%dT%H:%M:%SZ")


def build_stations():
    stations = {}
    for station_id, name, area, x, y, food, water in STATIONS:
        stations[station_id] = {
            "name": name,
            "area": area,
            "mapPosition": {"x": x, "y": y},
            "lastFoodAt": ("timestamp", timestamp(food)),
            "lastFoodBy": "Ecem",
            "lastWaterAt": ("timestamp", timestamp(water)),
            "lastWaterBy": "Cansu",
        }
    return stations


def build_reports(cats):
    reports = {}
    for report_id, cat_name, summary, description, place, hours in REPORTS:
        cat_id = next(
            (id for id, cat in cats.items() if cat["name"] == cat_name), None
        )
        reports[report_id] = {
            "catId": cat_id,
            "catName": cat_name,
            "summary": summary,
            "description": description,
            "place": place,
            "photoUrl": cats[cat_id]["photoUrl"] if cat_id else "",
            "status": "open",
            "authorUid": "seed",
            "createdAt": ("timestamp", timestamp(hours)),
            "resolvedAt": None,
            "resolvedBy": None,
        }
    return reports


def to_value(value):
    if value is None:
        return {"nullValue": None}
    if isinstance(value, tuple) and value[0] == "timestamp":
        return {"timestampValue": value[1]}
    if isinstance(value, bool):
        return {"booleanValue": value}
    if isinstance(value, (int, float)):
        return {"doubleValue": float(value)}
    if isinstance(value, str):
        return {"stringValue": value}
    if isinstance(value, list):
        return {"arrayValue": {"values": [to_value(v) for v in value]}}
    if isinstance(value, dict):
        return {"mapValue": {"fields": {k: to_value(v) for k, v in value.items()}}}
    raise TypeError(f"Unsupported value: {value!r}")


def write(collection, doc_id, data, mask=None):
    url = f"{BASE_URL}/{collection}/{urllib.parse.quote(doc_id)}"
    if mask:
        url += "?" + urllib.parse.urlencode(
            [("updateMask.fieldPaths", field) for field in mask]
        )
    body = json.dumps({"fields": {k: to_value(v) for k, v in data.items()}})
    request = urllib.request.Request(
        url,
        data=body.encode("utf-8"),
        method="PATCH",
        headers={"Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(request, timeout=30):
            pass
    except urllib.error.HTTPError as error:
        message = error.read().decode("utf-8", "replace")
        sys.exit(f"Writing {collection}/{doc_id} failed: {error.code} {message}")


def main():
    args = [a for a in sys.argv[1:] if a != "--dry-run"]
    dry_run = "--dry-run" in sys.argv
    path = args[0] if args else "cattrack_database.xlsx"

    cats = load_cats(path)
    collections = {
        "cats": cats,
        "stations": build_stations(),
        "reports": build_reports(cats),
    }

    missing_zone = [id for id, cat in cats.items() if not cat["zone"]]
    missing_photo = [id for id, cat in cats.items() if not cat["photoUrl"]]
    print(f"Cats without a zone: {', '.join(missing_zone) or 'none'}")
    print(f"Cats without a photo: {', '.join(missing_photo) or 'none'}")

    if dry_run:
        for name, docs in collections.items():
            print(f"{name}: {len(docs)} documents")
        first_cat = next(iter(cats.items()))
        print("Example cats/" + first_cat[0], json.dumps(first_cat[1], ensure_ascii=False, indent=2))
        print("Example reports/RP-001", json.dumps(collections["reports"]["RP-001"], ensure_ascii=False, indent=2))
        return

    for name, docs in collections.items():
        mask = CAT_FIELDS if name == "cats" else None
        for doc_id, data in docs.items():
            write(name, doc_id, data, mask)
        print(f"{name}: wrote {len(docs)} documents")


if __name__ == "__main__":
    main()
