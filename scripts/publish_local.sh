#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHANNEL="${ROOT}/.tmp-forge-channel"
PROJECT="${ROOT}/.tmp-consumer"
rm -rf "${CHANNEL}" "${PROJECT}"
mkdir -p "${CHANNEL}" "${PROJECT}"
echo "==> Publishing mojo-dotenv to file://${CHANNEL}"
(cd "${ROOT}" && pixi publish --target-channel "file://${CHANNEL}")
cat > "${PROJECT}/pixi.toml" <<TOML
[workspace]
name = "mojo-dotenv-consumer"
channels = ["file://${CHANNEL}", "https://conda.modular.com/max", "conda-forge"]
platforms = ["osx-arm64", "linux-64", "linux-aarch64"]
[dependencies]
mojo-dotenv = "*"
mojo = ">=1.3.0,<1.4.0"
TOML
cat > "${PROJECT}/main.mojo" <<'MOJO'
from dotenv import dotenv_values
from std.collections import Dict

def main() raises:
    # Inline via temp file
    from std.pathlib import Path
    var p = Path("/tmp/mojo-dotenv-smoke.env")
    p.write_text("NAME=mojo-dotenv\nVERSION=0.10.0\n")
    var cfg = dotenv_values(String(p))
    print(cfg["NAME"])
    print(cfg["VERSION"])
MOJO
echo "==> Consumer smoke"
(cd "${PROJECT}" && pixi install && pixi run mojo run main.mojo)
echo "==> OK"
