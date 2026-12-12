#!/usr/bin/env bash

if [ "$(uname -s)" == "Darwin" ]; then
  export PATH=${PATH}:/opt/homebrew/bin:/usr/sbin
fi

script_dir="$(cd "$(dirname "$(readlink -f "$0")")" || exit; pwd)"

#shellcheck source=/dev/null
. "${script_dir}/tmux-status.conf"

if [ ! -d "${TMUX_STORAGE_DIR}" ]; then
  mkdir -p "${TMUX_STORAGE_DIR}"
fi

if [ "$(uname -s)" == "Darwin" ]; then
  # coreutils may only be linked with its g prefix
  numfmt=$(command -v numfmt || command -v gnumfmt) || {
    echo "populate_storage_data: numfmt not found (brew install coreutils)" >&2
    exit 1
  }

  storage_info=$(diskutil info "${TMUX_STORAGE_MOUNT_POINT}" | awk '
            /Container Total Space/     { gsub(/[(]/, "", $6); total = $6 }
            /Container Free Space/ { gsub(/[(]/, "", $6); avail = $6 }
          END { printf("%s\n%s\n", total, avail) }')

  total_storage=$(echo "$storage_info" | head -1)
  available_storage=$(echo "$storage_info" | tail -1)
  used_storage=$((total_storage - available_storage))

  used_storage_fmt=$("${numfmt}" --to=si "${used_storage}")
  total_storage_fmt=$("${numfmt}" --to=si "${total_storage}")

  echo "${used_storage_fmt}/${total_storage_fmt}" > "${TMUX_STORAGE_FILE}" 2>/dev/null
else
  df --output=used,size -h "${TMUX_STORAGE_MOUNT_POINT}" | tail -1 | xargs echo -n | tr ' ' '/' > "${TMUX_STORAGE_FILE}"
fi
