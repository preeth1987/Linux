#!/bin/bash
BACKUP_FILE="$HOME/.tmux_backup.txt"
> "$BACKUP_FILE"

declare -A PROCESSED_WINDOWS

for pane_target in $(tmux list-panes -a -F '#{session_name}:#{window_index}.#{pane_index}'); do
    session=$(tmux display-message -t "$pane_target" -p '#{session_name}')
    w_idx=$(tmux display-message -t "$pane_target" -p '#{window_index}')
    w_name=$(tmux display-message -t "$pane_target" -p '#{window_name}')
    p_idx=$(tmux display-message -t "$pane_target" -p '#{pane_index}')
    path=$(tmux display-message -t "$pane_target" -p '#{pane_current_path}')
    [ -z "$path" ] && path="$HOME"

    win_id="${session}:${w_idx}"

    if [ -z "${PROCESSED_WINDOWS[$win_id]}" ]; then
        layout=$(tmux display-message -t "$pane_target" -p '#{window_layout}')
        
        # New Feature: Dynamically count total physical panes present in this window
        p_count=$(tmux list-panes -t "$win_id" | wc -l)
        
        echo "LAYOUT|$session|$w_idx|$w_name|$p_count|$layout" >> "$BACKUP_FILE"
        PROCESSED_WINDOWS[$win_id]=1
    fi

    echo "PANE|$session|$w_idx|$p_idx|$path" >> "$BACKUP_FILE"
done

echo "Comprehensive layout backup completed!"
