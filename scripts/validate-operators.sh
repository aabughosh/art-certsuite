#!/usr/bin/env python3
"""Fail CI if any operators/*.yaml is missing required fields or fails the schema."""

from __future__ import annotations

import json
import sys
from pathlib import Path

try:
    import yaml
    from jsonschema import Draft202012Validator
except ImportError:
    print("error: install pyyaml and jsonschema (pip install pyyaml jsonschema)", file=sys.stderr)
    sys.exit(2)

ROOT = Path(__file__).resolve().parents[1]
SCHEMA_PATH = ROOT / "schemas" / "operator.schema.json"
OPERATORS_DIR = ROOT / "operators"


def main() -> int:
    schema = json.loads(SCHEMA_PATH.read_text())
    validator = Draft202012Validator(schema)

    files = sorted(OPERATORS_DIR.glob("*.yaml")) + sorted(OPERATORS_DIR.glob("*.yml"))
    files = [p for p in files if p.name != ".gitkeep"]
    if not files:
        print(f"error: no operator YAML files under {OPERATORS_DIR}", file=sys.stderr)
        return 1

    failed = 0
    for path in files:
        print(f"validating {path.relative_to(ROOT)}")
        try:
            data = yaml.safe_load(path.read_text())
        except yaml.YAMLError as exc:
            print(f"  FAIL: invalid YAML: {exc}")
            failed += 1
            continue
        if not isinstance(data, dict):
            print("  FAIL: document must be a mapping")
            failed += 1
            continue
        errors = sorted(validator.iter_errors(data), key=lambda e: list(e.path))
        if errors:
            failed += 1
            for err in errors:
                loc = ".".join(str(p) for p in err.path) or "(root)"
                print(f"  FAIL: {loc}: {err.message}")
        else:
            print("  OK")

    if failed:
        print(f"\n{failed} file(s) failed schema validation")
        return 1
    print(f"\n{len(files)} operator file(s) valid")
    return 0


if __name__ == "__main__":
    sys.exit(main())
