#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 /absolute/path/to/config.json" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
CONFIG_PATH="$1"

export PYTHONPATH="${ROOT_DIR}/_src/AlphaRTC/modules/third_party/cmdinfer${PYTHONPATH:+:${PYTHONPATH}}"

cd "${ROOT_DIR}"
exec "${ROOT_DIR}/_src/AlphaRTC/target/bin/peerconnection_serverless" "${CONFIG_PATH}"
