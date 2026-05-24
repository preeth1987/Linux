#!/usr/bin/env bash

# Define the root directory where logs will be stored
TARGET_DIR="$HOME/tmux_history_logs"
mkdir -p "$TARGET_DIR"

# Fetch all panes in the format: session_name,window_index,pane_index
tmux list-panes -a -F '#{session_name},#{window_index},#{pane_index}' | while IFS=',' read -r session window pane; do

    # Sanitize session name to prevent directory traversal issues
    safe_session=$(echo "$session" | tr '/ ' '__')

    # Construct the organized filename: session_window_pane.log
    # Example output: session-name_w0_p1.log
    FILE_NAME="${safe_session}_w${window}_p${pane}.log"
    FILE_PATH="$TARGET_DIR/$FILE_NAME"

    # Capture the entire pane scrollback buffer up to 100,000 lines
    # Change "-S -100000" to "-S -" to grab the entire available buffer history
    tmux capture-pane -t "${session}:${window}.${pane}" -S -100000 -p > "$FILE_PATH"

    # Optional: Clean up empty trailing lines often found in empty buffers
    sed -i -e :a -e '/^\n*$/{$d;N;ba;}' "$FILE_PATH" 2>/dev/null

    echo "Saved: $FILE_PATH"
done
