#!/usr/bin/env bash

script_dir="$(cd "$(dirname "$(readlink -f "$0")")" || exit; pwd)"

#shellcheck source=/dev/null
. "${script_dir}/tmux-status.conf"

function get_interface_ip() {
  local interface

  if [ -z "$1" ]; then
    return
  fi

  interface="$1"

  if [ "$(uname -s)" == "Darwin" ]; then
    ifconfig "$interface" | grep "^[[:space:]]*inet " | xargs | cut -d" " -f2
  else
    ip addr show "$interface" | grep "^[[:space:]]*inet " | xargs | cut -d" " -f2 | cut -d "/" -f1
  fi
}

function get_ip_data() {
  local ip
  local output

  for interface in ${ETH_INTERFACES}; do
    ip=$(get_interface_ip "$interface")

    if [ -n "$ip" ]; then
      output+=" ${interface: 0:2}: $ip"
    fi
  done

  if [ -z "$output" ]; then
    echo "IP N/A"
  fi

  echo "$output" | xargs
}

function get_storage_data() {
  if [ ! -f "${TMUX_STORAGE_FILE}" ]; then
    echo "N/A"
    return
  fi

  cat "${TMUX_STORAGE_FILE}"
}

function get_time_data() {
  date --rfc-3339=seconds | cut -d "+" -f1
}

function get_task_data() {
  tasks_num=0
  due_tasks=$(task _id due.before:today or due:today 2>/dev/null)

  if [ -n "${due_tasks}" ]; then
    tasks_num=$(echo "${due_tasks}" | wc -l | xargs)
  fi

  if ((tasks_num == 1)); then
  echo "${tasks_num} task due"
  else
  echo "${tasks_num} tasks due"
  fi
}

function get_connectivity_data() {
  fping -c 1 -r 1 -p200 -t200 -q 1.1.1.1 && echo "🌐✅" || echo "🌐❌"
}

output=""

for module in ${MODULES}; do
  output+="| $(eval get_"${module}"_data) "
done

if [ -n "$output" ]; then
  output+="|"
fi

echo "$output"
