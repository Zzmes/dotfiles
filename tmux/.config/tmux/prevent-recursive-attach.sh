#!/bin/sh
# An inner terminal must not display a window that contains that same terminal.
socket=$1
client=$2
client_pid=$3
session=$4

pane_pids=$(tmux -S "$socket" list-panes -s -t "$session" -F '#{pane_pid}') || exit 0

if ! ps -A -o pid= -o ppid= | awk -v client="$client_pid" -v panes="$pane_pids" '
  { parent[$1] = $2 }
  END {
    count = split(panes, list, /[[:space:]]+/)
    for (i = 1; i <= count; i++) pane[list[i]] = 1

    pid = client
    while (pid > 1 && pid in parent) {
      if (pid in pane) exit 0
      if (parent[pid] == pid) break
      pid = parent[pid]
    }
    exit 1
  }
'; then
  exit 0
fi

# The client may have detached or switched sessions while the hook was running.
tmux -S "$socket" if-shell -F -t "$client" \
  "#{&&:#{==:#{client_pid},$client_pid},#{==:#{session_id},$session}}" \
  "detach-client -t $client -E 'echo tmux: this session already contains the current terminal.'"
