#!/bin/bash

LOG_DIR="logs"
LOG_FILE="$LOG_DIR/health.log"

CPU_THRESHOLD=${CPU_THRESHOLD:-80}
MEMORY_THRESHOLD=${MEMORY_THRESHOLD:-80}
DISK_THRESHOLD=${DISK_THRESHOLD:-80}
PROCESS_THRESHOLD=${PROCESS_THRESHOLD:-300}

mkdir -p "$LOG_DIR"

log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') | $1" | tee -a "$LOG_FILE"
}

monitor_system() {

    # CPU Usage
    read cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat
    IDLE1=$((idle + iowait))
    TOTAL1=$((user + nice + system + idle + iowait + irq + softirq + steal))

    sleep 1

    read cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat
    IDLE2=$((idle + iowait))
    TOTAL2=$((user + nice + system + idle + iowait + irq + softirq + steal))

    TOTAL_DIFF=$((TOTAL2 - TOTAL1))
    IDLE_DIFF=$((IDLE2 - IDLE1))

    if [ "$TOTAL_DIFF" -gt 0 ]; then
        CPU_USAGE=$((100 * (TOTAL_DIFF - IDLE_DIFF) / TOTAL_DIFF))
    else
        CPU_USAGE=0
    fi

    # Memory Usage
    MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.0f", $3/$2 * 100}')

    # Disk Usage
    DISK_USAGE=$(df / | awk 'NR==2 {gsub("%",""); print $5}')

    # Running Processes
    PROCESS_COUNT=$(ps -e --no-headers | wc -l)

    echo "======================================"
    echo "       SYSTEM HEALTH REPORT"
    echo "======================================"

    echo "CPU Usage: $CPU_USAGE%"
    echo "Memory Usage: $MEMORY_USAGE%"
    echo "Disk Usage: $DISK_USAGE%"
    echo "Running Processes: $PROCESS_COUNT"

    ALERT=0

    if [ "$CPU_USAGE" -gt "$CPU_THRESHOLD" ]; then
        log_message "ALERT: CPU usage is ${CPU_USAGE}%"
        ALERT=1
    fi

    if [ "$MEMORY_USAGE" -gt "$MEMORY_THRESHOLD" ]; then
        log_message "ALERT: Memory usage is ${MEMORY_USAGE}%"
        ALERT=1
    fi

    if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
        log_message "ALERT: Disk usage is ${DISK_USAGE}%"
        ALERT=1
    fi

    if [ "$PROCESS_COUNT" -gt "$PROCESS_THRESHOLD" ]; then
        log_message "ALERT: Running processes are $PROCESS_COUNT"
        ALERT=1
    fi

    if [ "$ALERT" -eq 0 ]; then
        log_message "HEALTHY: All system metrics are within limits."
    fi
}

# Continuous monitoring
if [ "$1" = "--interval" ]; then
    INTERVAL=${2:-10}

    while true; do
        clear
        monitor_system
        sleep "$INTERVAL"
    done
else
    monitor_system
fi
