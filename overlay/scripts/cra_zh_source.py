"""Recover the original English literals for upstream's generated index check."""
import json
from pathlib import Path

def canonical_source(root, path, text):
    table = json.loads((Path(root) / "scripts/cra-zh-source-map.json").read_text())
    for localized, original in table.get(path, []):
        text = text.replace(localized, original)
    return text
