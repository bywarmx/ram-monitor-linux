#!/bin/bash

# Configuration
THRESHOLD=95
CHECK_INTERVAL=5
LOG_FILE="/var/log/ram_monitor.log"

# Create log file if it doesn't exist and we have write permissions
touch "$LOG_FILE" 2>/dev/null

log_message() {
    echo -e "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE" 2>/dev/null || echo -e "$(date '+%Y-%m-%d %H:%M:%S') - $1"
}

# Ensure script is run as root
if [ "$EUID" -ne 0 ]; then
    echo "This script must be run as root to drop caches. Please run with sudo or as root."
    exit 1
fi

log_message "RAM Monitor started. Threshold: ${THRESHOLD}%, Interval: ${CHECK_INTERVAL}s"

while true; do
    # Get memory info
    mem_total=$(grep MemTotal /proc/meminfo | awk '{print $2}')
    mem_available=$(grep MemAvailable /proc/meminfo | awk '{print $2}')
    
    if [ -n "$mem_total" ] && [ -n "$mem_available" ]; then
        # Calculate used RAM percentage
        ram_usage=$(( (mem_total - mem_available) * 100 / mem_total ))
        
        if [ "$ram_usage" -ge "$THRESHOLD" ]; then
            log_message "WARNING: RAM usage at ${ram_usage}% (exceeded threshold of ${THRESHOLD}%)"
            
            # Find the top 5 memory consuming processes for logging
            top_processes=$(ps -eo pid,user,%mem,cmd --sort=-%mem | head -n 6)
            log_message "Top memory-consuming processes before cleanup:\n$top_processes"
            
            # Sync filesystem to prevent data loss and ensure clean write caches
            sync
            
            # Drop PageCache, dentries and inodes
            echo 3 > /proc/sys/vm/drop_caches
            
            # Compact memory to reduce fragmentation
            if [ -f /proc/sys/vm/compact_memory ]; then
                echo 1 > /proc/sys/vm/compact_memory
            fi
            
            # Wait a moment and check again
            sleep 2
            mem_available_new=$(grep MemAvailable /proc/meminfo | awk '{print $2}')
            ram_usage_new=$(( (mem_total - mem_available_new) * 100 / mem_total ))
            
            log_message "RAM cleaned. New RAM usage: ${ram_usage_new}%"
            
            # Cooldown to avoid continuous dropping under heavy load
            sleep 15
        fi
    fi
    sleep "$CHECK_INTERVAL"
done
