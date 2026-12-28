#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <epNN-slug> [base_map_path]" >&2
  exit 1
fi

EP_NAME="$1"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PACK_DIR="${ROOT}/staging/packs/${EP_NAME}"
DEST_DIR="${ROOT}/episodes/sdet_reels/${EP_NAME}"
EXPECTED_SHA="b5cdd2ab8a4547a559a070c1b25f3a22271817760631432814e4d43b7b1843e0"

if [[ -n "${2:-}" ]]; then
  BASE_MAP="$2"
elif [[ -f "${ROOT}/base-map/office_base_v2_detailed.rbxl" ]]; then
  BASE_MAP="${ROOT}/base-map/office_base_v2_detailed.rbxl"
elif [[ -f "${ROOT}/base-map/office_base_v2.rbxl" ]]; then
  BASE_MAP="${ROOT}/base-map/office_base_v2.rbxl"
else
  BASE_MAP="${ROOT}/base-map/office_base.rbxl"
fi

if [[ ! -d "${PACK_DIR}" ]]; then
  echo "ERROR: Staging pack not found: ${PACK_DIR}" >&2
  exit 1
fi
if [[ ! -f "${BASE_MAP}" ]]; then
  echo "ERROR: Base map not found: ${BASE_MAP}" >&2
  exit 1
fi

# 1. Verify canonical office_base.rbxl SHA-256 is unchanged
ACTUAL_SHA="$(shasum -a 256 "${ROOT}/base-map/office_base.rbxl" | awk '{print $1}')"
if [[ "${ACTUAL_SHA}" != "${EXPECTED_SHA}" ]]; then
  echo "ERROR: office_base.rbxl SHA-256 mismatch: ${ACTUAL_SHA}" >&2
  exit 1
fi

# 2. Scaffold destination directory using new_episode.py if present, else mkdir
if [[ -f "${ROOT}/shared/tools/new_episode.py" ]]; then
  python3 "${ROOT}/shared/tools/new_episode.py" "${EP_NAME}" >/dev/null 2>&1 || true
fi
mkdir -p "${DEST_DIR}"/{cinematic,preview,audio/sfx}

# 3. Copy pack deliverables (non-destructive to source)
for sub in cinematic preview audio; do
  if [[ -d "${PACK_DIR}/${sub}" ]]; then
    cp -R "${PACK_DIR}/${sub}/." "${DEST_DIR}/${sub}/"
  fi
done
for f in script.md manifest.json social_publish.txt; do
  if [[ -f "${PACK_DIR}/${f}" ]]; then
    cp "${PACK_DIR}/${f}" "${DEST_DIR}/${f}"
  fi
done

# 4. Copy base map into epNN_slug.rbxl without modifying source
RBXL_NAME="${EP_NAME//-/_}.rbxl"
cp "${BASE_MAP}" "${DEST_DIR}/${RBXL_NAME}"

# 4a. Inject the episode cinematic (and ChairFollow on OfficeV2 maps)
if command -v lune >/dev/null 2>&1; then
  for lua in "${DEST_DIR}"/cinematic/Ep*Cinematic.lua; do
    [[ -f "${lua}" ]] || continue
    lune run "${ROOT}/shared/tools/inject_cinematic.luau" "${DEST_DIR}/${RBXL_NAME}" "${lua}"
  done
  if [[ "$(basename "${BASE_MAP}")" == office_base_v2* ]]; then
    lune run "${ROOT}/shared/tools/inject_cinematic.luau" "${DEST_DIR}/${RBXL_NAME}" \
      "${ROOT}/shared/studio-scripts/ChairFollow.client.lua" ChairFollow
  fi
fi

# 4b. Mandatory Lune pre-flight gate before opening Studio
if command -v lune >/dev/null 2>&1; then
  lune run "${ROOT}/shared/tools/validate_rbxl.luau" "${DEST_DIR}/${RBXL_NAME}"
else
  echo "WARN: lune not found; skipping headless .rbxl pre-flight check" >&2
fi

# 5. Re-verify canonical office_base.rbxl SHA-256
AFTER_SHA="$(shasum -a 256 "${ROOT}/base-map/office_base.rbxl" | awk '{print $1}')"
if [[ "${AFTER_SHA}" != "${EXPECTED_SHA}" ]]; then
  echo "ERROR: office_base.rbxl modified during copy!" >&2
  exit 1
fi

echo "OK: Scaffolded ${DEST_DIR} (base: $(basename "${BASE_MAP}") -> ${RBXL_NAME})"
