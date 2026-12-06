#!/bin/sh
# Host-wide CPU load and used memory, shown as percentages.
export LC_ALL=C

resource_samples() (
  # Prefer the open-source native sampler when it is installed on the tmux host.
  if command -v tmux-mem-cpu-load >/dev/null 2>&1; then
    # A bounded batch lets tmux reuse one status job across several redraws.
    for sample in 1 2 3 4 5 6 7 8; do
      tmux-mem-cpu-load --interval 1 --graph-lines 0 --averages-count 0 --mem-mode 2 | awk '
        $1 ~ /^[0-9]+(\.[0-9]+)?%$/ && $2 ~ /^[0-9]+(\.[0-9]+)?%/ {
          printf "%.0f%% %.0f%%\n", $2, $1
          found = 1
        }
        END { if (!found) exit 1 }
      ' || break
      [ "$sample" -ne 8 ] || exit 0
    done
  fi

  case "$host_os" in
    Darwin)
      total_bytes=$(/usr/sbin/sysctl -n hw.memsize 2>/dev/null)
      /usr/bin/top -l 2 -s 1 -n 0 2>/dev/null | awk -v total_bytes="$total_bytes" '
        function gib(value, unit) {
          unit = substr(value, length(value), 1)
          if (unit == "T") return value * 1024
          if (unit == "G") return value + 0
          if (unit == "M") return value / 1024
          if (unit == "K") return value / 1048576
          return value / 1073741824
        }
        /^CPU usage:/ { cpu = 100 - $7; have_cpu = 1 }
        /^PhysMem:/ { used = gib($2) }
        END {
          if (have_cpu && total_bytes > 0)
            printf "%.0f%% %.0f%%\n", cpu, 100 * used / (total_bytes / 1073741824)
          else
            print "-- --"
        }
      '
      ;;
    Linux)
      awk '
        function sample() {
          getline < "/proc/stat"
          close("/proc/stat")
          total = $2 + $3 + $4 + $5 + $6 + $7 + $8 + $9
          idle = $5 + $6
        }
        BEGIN {
          sample()
          old_total = total
          old_idle = idle
          system("sleep 1")
          sample()
          ticks = total - old_total
          cpu = ticks > 0 ? 100 * (1 - (idle - old_idle) / ticks) : 0
        }
        /^MemTotal:/ { memory = $2 }
        /^MemAvailable:/ { available = $2; have_memory = 1 }
        END {
          if (memory > 0 && have_memory)
            printf "%.0f%% %.0f%%\n", cpu, 100 * (memory - available) / memory
          else
            printf "%.0f%% --\n", cpu
        }
      ' /proc/meminfo
      ;;
    *) printf '%s\n' '-- --' ;;
  esac
)

gpu_usage() {
  case "$host_os" in
    Darwin)
      /usr/sbin/ioreg -r -c IOAccelerator -d 1 -w 0 |
        awk '
          match($0, /"(Device Utilization %|GPU Activity\(%\))"[[:space:]]*=[[:space:]]*[0-9]+/) {
            value = substr($0, RSTART, RLENGTH)
            sub(/.*=[[:space:]]*/, "", value)
            if (!found || value + 0 > peak) peak = value + 0
            found = 1
          }
          END { if (found) printf "%d%%\n", peak; else print "--" }
        '
      ;;
    Linux)
      {
        if command -v nvidia-smi >/dev/null 2>&1; then
          nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null
        fi
        for busy in /sys/class/drm/card*/device/gpu_busy_percent; do
          [ -r "$busy" ] && cat "$busy" 2>/dev/null
        done
      } | awk '
        NF == 1 && $1 ~ /^[0-9]+$/ {
          if (!found || $1 + 0 > peak) peak = $1 + 0
          found = 1
        }
        END { if (found) printf "%d%%\n", peak; else print "--" }
      '
      ;;
    *) printf '%s\n' '--' ;;
  esac
}

host_os=$(uname -s)

# A Ghostty client with the local companion font can draw the wider GPU glyph.
gpu_icon='󰢮'
if [ "${1-}" = xterm-ghostty ] && [ -r "$HOME/Library/Fonts/TmuxLucideGPU.ttf" ]; then
  gpu_icon='󵀀'
fi

print_metric() {
  printf '#[fg=%s]%s #[fg=#c6d0f5] %s #[fg=#51576d]▏' "$1" "$2" "$3"
}

resource_samples | while read -r cpu memory; do
  print_metric '#ef9f76' '' "$cpu"
  print_metric '#ca9ee6' '' "$memory"
  print_metric '#a6d189' "$gpu_icon" "$(gpu_usage)"
  printf '\n'
done
