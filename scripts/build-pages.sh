#!/usr/bin/env bash
set -euo pipefail

ARTIFACTS_DIR="${1:?Usage: scripts/build-pages.sh <artifacts-dir> <output-dir>}"
SITE_DIR="${2:?Usage: scripts/build-pages.sh <artifacts-dir> <output-dir>}"

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "${SITE_DIR}"
cp "${ROOT}/pages/style.css" "${SITE_DIR}/style.css"

render_template() {
    local template="$1"
    local output="$2"
    local target="$3"
    local arch="$4"
    local files="$5"

    sed \
        -e "s|<!--TARGET-->|${target}|g" \
        -e "s|<!--ARCH-->|${arch}|g" \
        "${template}" |
        awk -v files="${files}" '
            /<!--FILES-->/ {
                printf "%s\n", files
                next
            }
            { print }
        ' > "${output}"
}

root_files=""

for target_file in "${ROOT}"/targets/*.env; do
    target="$(basename "${target_file}" .env)"
    # Target env files are shell-compatible assignments.
    # shellcheck disable=SC1090
    source "${target_file}"

    pkg_dir="${ARTIFACTS_DIR}/build-${target}/pkg"
    dest_dir="${SITE_DIR}/${target}/${APK_ARCH}"

    if [ ! -d "$pkg_dir" ]; then
        echo "Missing APK artifact directory: ${pkg_dir}" >&2
        exit 1
    fi

    mkdir -p "${dest_dir}"
    cp "${pkg_dir}"/*.apk "${pkg_dir}"/packages.adb "${dest_dir}/"
    cp "${pkg_dir}/${APK_KEY_NAME}" "${dest_dir}/"

    root_files="${root_files}<li><a href=\"${target}/${APK_ARCH}/\">${target} (${APK_ARCH})</a></li>
"

    package_files=""
    for file in "$dest_dir"/*; do
        name="$(basename "${file}")"
        size="$(du -h --apparent-size "${file}" | cut -f1)"
        package_files="${package_files}<li><a href=\"${name}\">${name}</a><span>${size}</span></li>
"
    done

    render_template \
        "${ROOT}/pages/target-index.html" \
        "${dest_dir}/index.html" \
        "${target}" \
        "${APK_ARCH}" \
        "${package_files}"
done

render_template \
    "${ROOT}/pages/index.html" \
    "${SITE_DIR}/index.html" \
    "" \
    "" \
    "${root_files}"