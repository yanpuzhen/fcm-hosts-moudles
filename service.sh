#!/system/bin/sh
# Do NOT assume where your module is located.
# ALWAYS use $MODDIR if you need to know where this script and module is placed.
# This will make sure your module will still work if Magisk change its mount point in the future
MODDIR=${0%/*}

# Target URL for hosts file (using fastly.jsdelivr.net for acceleration)
HOSTS_URL="https://fastly.jsdelivr.net/gh/yanpuzhen/fcm-hosts@main/hosts.txt"
# Local hosts file path (within the module)
HOSTS_FILE="$MODDIR/system/etc/hosts"
# WebUI Info
WEBROOT="$MODDIR/webroot"
STATUS_FILE="$WEBROOT/status.json"

# Wait for boot to finish
while [ -z "$(getprop sys.boot_completed)" ]; do
  sleep 10
done

# Wait for network connectivity
# Pinging generic DNS (8.8.8.8) to check for internet access
while ! ping -c 1 -W 1 8.8.8.8 >/dev/null 2>&1; do
  sleep 10
done

# Main loop
while true; do
  # Download temporarily
  # -k to allow insecure (sometimes needed on old android/curl versions if certs are missing, 
  # though standard should have them. strict is better but -k is safer for compatibility)
  # -L to follow redirects
  if curl -k -L -o "$MODDIR/hosts.tmp" "$HOSTS_URL"; then
    # Validate the file is not empty
    if [ -s "$MODDIR/hosts.tmp" ]; then
      # Update the hosts file
      mkdir -p "$(dirname "$HOSTS_FILE")"
      cat "$MODDIR/hosts.tmp" > "$HOSTS_FILE"
      
      # Count lines (approximate IP count)
      IP_COUNT=$(grep -cE '^[0-9]' "$HOSTS_FILE")
      
      # Update Status JSON
      mkdir -p "$WEBROOT"
      DATE=$(date "+%Y-%m-%d %H:%M:%S")
      echo "{\"status\": \"success\", \"last_update\": \"$DATE\", \"ip_count\": $IP_COUNT, \"message\": \"Hosts updated successfully\"}" > "$STATUS_FILE"

      # Optional: Log success (logcat)
      log -t "FCM_Hosts_Updater" "Hosts updated successfully."
    else
      # Empty file downloaded
      mkdir -p "$WEBROOT"
      DATE=$(date "+%Y-%m-%d %H:%M:%S")
      echo "{\"status\": \"fail\", \"last_update\": \"$DATE\", \"ip_count\": 0, \"message\": \"Downloaded file was empty\"}" > "$STATUS_FILE"
      
      log -t "FCM_Hosts_Updater" "Downloaded file was empty."
    fi
    rm -f "$MODDIR/hosts.tmp"
  else
    # Download failed
    mkdir -p "$WEBROOT"
    # Keep old status if exists, but strictly we should probably update timestamp of check
    # For now, let's write a failure status
    DATE=$(date "+%Y-%m-%d %H:%M:%S")
    echo "{\"status\": \"fail\", \"last_update\": \"$DATE\", \"ip_count\": 0, \"message\": \"Network download failed\"}" > "$STATUS_FILE"

    log -t "FCM_Hosts_Updater" "Download failed."
  fi

  # Sleep for 1 hour (3600 seconds)
  sleep 3600
done
