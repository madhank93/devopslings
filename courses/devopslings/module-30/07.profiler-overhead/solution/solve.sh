#!/usr/bin/env bash
# Reference solution — used by the contract test, not by students.
#
# The profiler's cost is per sample, and what a sample costs depends on the
# CPU: 50 Hz is under 1% on a fast machine and over 2% on a slow one. So the
# rate comes from measurement: step down until the median of three runs sits
# well under the 2% budget. 20 Hz still leaves the check about 300
# samples in its 25 s window, three times its floor.
set -euo pipefail
mkdir -p /obs/answers
median_cost() {
  for _ in 1 2 3; do
    taskset -c 0 python3 /obs/quotes/service.py --bench 5 | jq -r .profiler_cpu_percent
  done | sort -g | sed -n 2p
}
for rate in 50 30 20; do
  sed -i "s/^sample_rate = .*/sample_rate = $rate/" /obs/quotes/profiling.ini
  cost=$(median_cost)
  echo "sample_rate=$rate: profiler takes ${cost}% of the CPU (median of 3)"
  awk -v c="$cost" 'BEGIN { exit !(c < 1.2) }' && break
done
printf 'sample_rate=%s\noverhead_percent=%s\n' "$rate" "$cost" > /obs/answers/overhead.txt
# The check reads the profile of the 25 s after the last restart: start that
# window after the measurements above, not during them.
touch /obs/run/quotes.restart
