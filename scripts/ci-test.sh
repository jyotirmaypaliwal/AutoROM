#!/usr/bin/env bash
set -e

test_init() {
  set -e
  python -m venv env
  source env/bin/activate

  pip install -U pip setuptools
  pip install multi-agent-ale-py
}

test_cleanup() {
  set -e
  deactivate
  rm -r env
}

# Test procedure
test_autorom() {
  set -e

  # Get install flag
  local install_to_pkgs=false
  while getopts 'i' opt; do
    case $opt in
        i) install_to_pkgs=true ;;
    esac
  done

  # work in new directory
  mkdir -p roms && pushd roms

  if [ "$install_to_pkgs" = true ]; then
    # conditionally install to packages
    AutoROM --accept-license
    python - <<'PYTHON'
from pathlib import Path

import multi_agent_ale_py

rom = Path(multi_agent_ale_py.__file__).with_name("roms") / "pong.bin"
assert rom.is_file() and rom.stat().st_size, rom
PYTHON
  else
    # generic install
    AutoROM --accept-license --install-dir .
    test -s pong.bin
  fi

  # cleanup
  popd && rm -r roms
}

./scripts/build-dist.sh

# Test local pip install with installing to packages
echo "::group::Test AutoROM CLI install"
test_init

pip install --find-links dist/ --no-cache-dir AutoROM

test_autorom -i
test_cleanup
echo "::endgroup::"

# Test installing the source dist
echo "::group::Test AutoROM no install"
test_init
pip install --find-links dist/ --no-cache-dir AutoROM

test_autorom
test_cleanup
echo "::endgroup::"

# Test installing the source dist when accepting the license
echo "::group::Test AutoROM[accept-rom-license]"
test_init
pip install --find-links dist/ --no-cache-dir AutoROM[accept-rom-license]

test_autorom
test_cleanup
echo "::endgroup::"
