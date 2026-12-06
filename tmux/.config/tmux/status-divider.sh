#!/bin/sh
# Fill only the free status cells after the window list.
awk -v width="$1" -v height="$2" -v reserved="$3" -v tabs="$4" -v panes="$5" '
BEGIN {
  n = split(tabs, sizes, " ")
  for (i = 1; i <= n; i++) start += sizes[i]

  n = split(panes, layout, " ")
  for (i = 1; i <= n; i++) {
    split(layout[i], pane, ":")
    if (pane[5] == 1) continue
    tiled++
    if (pane[3] != height - 1) continue

    left = pane[1] - 1
    right = pane[2] + 1
    before[right] = 1
    after[left] = 1
    active_before[right] = pane[4]
    active_after[left] = pane[4]
  }

  column = start + 0
  for (x = start + 0; x < width - reserved; x++) {
    if (!before[x] || !after[x]) continue
    # tmux uses the right pane color on the lower half of a two-pane split.
    active = active_after[x] || (tiled > 2 && active_before[x])
    printf "%*s#[fg=%s]│#[default]", x - column, "", active ? "#8caaee" : "#626880"
    column = x + 1
  }
  if (column > start) printf "\n"
}'
