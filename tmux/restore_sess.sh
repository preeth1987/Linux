#!/bin/bash
BACKUP_FILE="$HOME/.tmux_backup.txt"

if [ ! -f "$BACKUP_FILE" ]; then
    echo "Error: Backup file $BACKUP_FILE not found."
    exit 1
fi

declare -A CREATED_SESSIONS

echo "Phase 1: Rebuilding session container hierarchies and injecting physical split slots..."
while IFS='|' read -r type arg1 arg2 arg3 arg4 arg5; do
    [ "$type" != "LAYOUT" ] && continue
    session="$arg1"
    w_idx="$arg2"
    w_name="$arg3"
    p_count="$arg4"
    layout="$arg5"

    if [ -z "${CREATED_SESSIONS[$session]}" ]; then
        tmux new-session -d -s "$session" -n "$w_name"
        CREATED_SESSIONS[$session]=1
        
        current_idx=$(tmux display-message -t "$session:" -p '#{window_index}')
        if [ "$current_idx" != "$w_idx" ]; then
            tmux move-window -s "${session}:${current_idx}" -t "${session}:${w_idx}" 2>/dev/null
        fi
    else
        tmux new-window -t "${session}:${w_idx}" -n "$w_name" 2>/dev/null
    fi

    # CRITICAL FIX: If a window requires multiple panes, spawn empty raw slots first
    if [ "$p_count" -gt 1 ]; then
        for ((i=1; i<p_count; i++)); do
            tmux split-window -t "${session}:${w_idx}" -d 2>/dev/null
        done
    fi

    # Apply the structural layout hash across the newly opened pane slots
    tmux select-layout -t "${session}:${w_idx}" "$layout" 2>/dev/null

done < "$BACKUP_FILE"

# Give tmux 2.7 a brief moment to map indices sequentially
sleep 0.4

echo "Phase 2: Restoring working directories inside every pane..."
while IFS='|' read -r type arg1 arg2 arg3 arg4 arg5; do
    [ "$type" != "PANE" ] && continue
    session="$arg1"
    w_idx="$arg2"
    p_idx="$arg3"
    path="$arg4"
    [ -z "$path" ] && path="$HOME"

    target_pane="${session}:${w_idx}.${p_idx}"

    # Target via sending literal keystrokes to ensure nested shell traversal
    tmux send-keys -t "$target_pane" "clear" C-m
    tmux send-keys -t "$target_pane" "cd \"$path\"" C-m
    tmux send-keys -t "$target_pane" "clear" C-m

done < "$BACKUP_FILE"

echo "All multi-pane environments have been completely restored!"
