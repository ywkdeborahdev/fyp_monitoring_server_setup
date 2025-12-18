#!/bin/bash
API_URL="http://host.docker.internal:3001/write"
SERVER_ID=1

# Check if the environment variable is set
if [ -z $SERVER_ID ]; then
  echo "Warning: Environment variable $SERVER_ID is not set."
fi

# Monitor journalctl logs
journalctl -u ssh -f --no-pager --output=short-unix | while read -r line; do

  # Extract the full timestamp (with microseconds)
  raw_timestamp=$(echo "$line" | awk '{print $1}')
  
  # Extract integer seconds part of timestamp
  timestamp_sec=$(echo "$raw_timestamp" | cut -d. -f1)
  
  # Convert to human-readable format
  readable_timestamp=$(TZ="Asia/Hong_Kong" date -d @"$timestamp_sec" +"%Y-%m-%dT%H:%M:%S")
  
  # Replace only the timestamp part (first field) with readable timestamp
  # Extract the rest of the line (everything after first space)
  rest_of_line="${line#* }"
  
  # Construct the new line with readable timestamp + rest of line
  modified_message="$readable_timestamp $rest_of_line"
  # modified_message="$rest_of_line"
  
  # Print or process the new line
  echo "$new_line"


  echo "Timestamp: $timestamp_sec"
  echo "Server: $SERVER_ID"
  echo "Message: $modified_message"

  # Construct JSON payload (escape quotes if needed)
json_payload=$(jq -n \
  --arg ts "$timestamp_sec" \
  --arg server "$SERVER_ID" \
  --arg msg "$modified_message" \
  '{timestamp: $ts, server: $server, message: $msg}')

  # Send POST request with JSON payload
curl -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d "$json_payload"

done
