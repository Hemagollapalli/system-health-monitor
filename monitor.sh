#!/bin/bash

source ./config.sh

TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
ALERTS=()

CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' | cut -d'.' -f1)
CPU_USAGE=$((100 - CPU_IDLE))

MEM_TOTAL=$(free | grep Mem | awk '{print $2}')
MEM_USED=$(free | grep Mem | awk '{print $3}')
MEM_USAGE=$(( (MEM_USED * 100) / MEM_TOTAL ))

DISK_USAGE=$(df / | tail -1 | awk '{print $5}' | tr -d '%')

log_snapshot() {
  echo "[$TIMESTAMP] CPU: ${CPU_USAGE}%  MEM: ${MEM_USAGE}%  DISK: ${DISK_USAGE}%" >> "$LOG_FILE"
}

check_threshold() {
  local name=$1 value=$2 threshold=$3
  if [ "$value" -ge "$threshold" ]; then
    ALERTS+=("ALERT: $name usage is ${value}% (threshold: ${threshold}%)")
  fi
}

check_threshold "CPU"    "$CPU_USAGE"  "$CPU_THRESHOLD"
check_threshold "Memory" "$MEM_USAGE"  "$MEMORY_THRESHOLD"
check_threshold "Disk"   "$DISK_USAGE" "$DISK_THRESHOLD"

echo "======================================"
echo "  System Health Report — $TIMESTAMP"
echo "======================================"
printf "  CPU Usage   : %s%%\n" "$CPU_USAGE"
printf "  Memory Usage: %s%%\n" "$MEM_USAGE"
printf "  Disk Usage  : %s%%\n" "$DISK_USAGE"
echo "--------------------------------------"

if [ ${#ALERTS[@]} -eq 0 ]; then
  echo "  Status: All systems healthy"
else
  for alert in "${ALERTS[@]}"; do
    echo "  !! $alert"
  done
fi
echo "======================================"

log_snapshot
