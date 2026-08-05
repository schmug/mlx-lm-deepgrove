#!/bin/sh
# Create a uv venv and install mlx-lm with Maple support.
set -e
cd "$(dirname "$0")"
command -v uv >/dev/null || { echo "uv not found — install it: curl -LsSf https://astral.sh/uv/install.sh | sh"; exit 1; }

host_arch=$(uname -m)

# mlx publishes macOS wheels for Apple Silicon only. A bare "--python 3.12"
# resolves to the first python3.12 on PATH, which may be an x86_64 build (e.g.
# installed under Rosetta) — that yields a macosx_*_x86_64 platform tag and
# makes mlx unresolvable. Ask for a native-arch interpreter explicitly.
python_req=3.12
if [ "$(uname -s)" = "Darwin" ] && [ "$host_arch" = "arm64" ]; then
    python_req=cpython-3.12-macos-aarch64
fi

# Reuse an existing venv only if its interpreter matches the host arch;
# otherwise every later run would keep failing against the same bad venv.
if [ -d .venv ]; then
    venv_arch=$(.venv/bin/python -c 'import platform; print(platform.machine())' 2>/dev/null || echo unknown)
    if [ "$venv_arch" != "$host_arch" ]; then
        echo "Existing .venv has a $venv_arch interpreter on a $host_arch host — recreating it."
        rm -rf .venv
    fi
fi

[ -d .venv ] || uv venv --python "$python_req"
uv pip install -e . rich
echo "Done. Activate with: source .venv/bin/activate"
