#!/bin/bash

# --- Configuration ---
SERVER_ID=3
OUTPUT_FILE="ssh_logs.json"

# --- Main Script Logic ---

# This command is the core of the script. Let's break it down:
#
# 1. journalctl -u ssh --no-pager -n 10 --output=short-iso
#    - '-u ssh': Gets logs only from the ssh service.
#    - '--no-pager': Disables interactive scrolling (important for scripts).
#    - '-n 10': Retrieves the latest 10 log entries.
#    - '--output=short-iso': Formats the output to include an ISO-8601 timestamp,
#      which is a reliable format for the 'date' command to parse.
#
# 2. | while IFS= read -r line; do ... done
#    - This reads the output from journalctl line by line.
#
# 3. Inside the loop:
#    - We extract the raw timestamp from the log line.
#    - We then use the 'date' command to reformat it into UTC with a 'Z' suffix.
#
# 4. | jq -s '.'
#    - The '-s' (slurp) flag tells jq to read all the JSON objects from the loop
#      and collect them into a single array.

journalctl -u ssh --no-pager -n 10 --output=short-iso | while IFS= read -r line; do
  # Extract the raw ISO-8601 timestamp (e.g., "2025-07-24T07:20:55+0000")
  rawDateTime=$(echo "$line" | awk '{print $1}')

  # Convert the timestamp to the desired UTC format with a 'Z' suffix
  utcDateTime=$(date -u -d "$rawDateTime" +"%Y-%m-%dT%H:%M:%SZ")

  # Use jq to create a JSON object for the current line.
  # The 'message' field now uses the complete, original log line.
  jq -n \
    --arg dt "$utcDateTime" \
    --argjson srv "$SERVER_ID" \
    --arg msg "$line" \
    '{dateTime: $dt, server: $srv, message: $msg}'
done | jq -s '.' > "$OUTPUT_FILE"

echo "Successfully generated $OUTPUT_FILE with the latest 10 SSH log entries."

