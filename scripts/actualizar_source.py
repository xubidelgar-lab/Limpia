#!/usr/bin/env python3
"""Añade una versión nueva al principio de source.json (formato de fuente AltStore/SideStore)."""
import argparse
import datetime
import json
import pathlib

p = argparse.ArgumentParser()
p.add_argument("--version", required=True)
p.add_argument("--build", required=True)
p.add_argument("--size", required=True, type=int)
p.add_argument("--url", required=True)
p.add_argument("--file", default="source.json")
a = p.parse_args()

ruta = pathlib.Path(a.file)
fuente = json.loads(ruta.read_text(encoding="utf-8"))
app = fuente["apps"][0]
nueva = {
    "version": a.version,
    "buildVersion": a.build,
    "date": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    "localizedDescription": f"Versión {a.version}",
    "downloadURL": a.url,
    "size": a.size,
    "minOSVersion": "26.0",
}
app["versions"] = [nueva] + [v for v in app.get("versions", []) if v.get("version") != a.version]
ruta.write_text(json.dumps(fuente, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
print(f"source.json -> {a.version} ({a.build}), {a.size} bytes")
