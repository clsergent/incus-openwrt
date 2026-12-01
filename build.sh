#!/bin/sh
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
VERSION="${1:?Usage: ./build.sh <incus-version> <target>}"
TARGET="${2:?Usage: ./build.sh <incus-version> <target>}"
VERSION_FILE="$ROOT/versions/$VERSION.env"
TARGET_FILE="$ROOT/targets/$TARGET.env"

[ -f "$VERSION_FILE" ] || {
    echo "Missing version configuration: $VERSION_FILE" >&2
    exit 1
}
[ -f "$TARGET_FILE" ] || {
    echo "Missing target configuration: $TARGET_FILE" >&2
    exit 1
}

OUTPUT_DIR="${OUTPUT_DIR:-${ROOT}/output/${TARGET}}"
mkdir -p "$OUTPUT_DIR"

cd "${ROOT}"

# Compose reads both env files directly. The selected version and target
# are set in the process environment, which takes precedence over env files.
INCUS_VERSION="${VERSION}" TARGET="${TARGET}" \
docker compose \
    --project-directory "$ROOT" \
    --env-file "$VERSION_FILE" \
    --env-file "$TARGET_FILE" \
    -f - \
    run --build --rm --no-deps \
    --user "$(id -u):$(id -g)" \
    --volume "$OUTPUT_DIR:/mnt" \
    builder <<'YAML'
services:
  builder:
    build:
      context: .
      args:
        - INCUS_VERSION
        - ALPINE_VERSION
        - EUDEV_VERSION
        - DBUS_VERSION
        - ATTR_VERSION
        - SQUASHFS_VERSION
        - XZ_VERSION
        - ARCH_CFLAGS
        - GOOS
        - GOARCH
        - GOARM64
    command: ["sh", "-c", "cp -a /output/. /mnt/"]
YAML

echo "Binaries in ${OUTPUT_DIR}:"
ls -lh "${OUTPUT_DIR}"