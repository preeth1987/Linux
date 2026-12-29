#!/bin/bash

# 1. Get a list of running tmux session names
SESSIONS=$(tmux list-sessions -F "#S" 2>/dev/null)

# 2. If sessions exist, prompt the user to choose one
if [ -n "$SESSIONS" ]; then
    echo "====================================="
    echo "       Active Tmux Sessions          "
    echo "====================================="
    
    PS3="Select a session number (or choose New Session): "
    
    select OPTION in "Create New Session" $SESSIONS "Exit"; do
        case $OPTION in
            "Exit")
                echo "Exiting script."
                exit 0
                ;;
            "Create New Session")
                break # Break out of select loop to prompt for name below
                ;;
            "")
                echo "Invalid choice. Please pick a number from the list."
                ;;
            *)
                echo "Attaching to session: $OPTION..."
                tmux attach-session -t "$OPTION"
                exit 0
                ;;
        esac
    done
fi

# 3. Prompt user for a custom session name
echo "====================================="
read -p "Enter a name for the new session: " SESSION

# Sanitize input: Use a default name if the user just presses Enter
if [ -z "$SESSION" ]; then
    SESSION="dev"
fi

# 4. Layout Creation Logic
tmux has-session -t "$SESSION" 2>/dev/null
if [ $? != 0 ]; then
    echo "Creating new workspace layout in session '$SESSION'..."
    
    # Create session and first window
    tmux new-session -s "$SESSION" -n "Editor" -d
    #tmux send-keys -t "$SESSION:Editor" "bash" C-m

    # Create second window and split it
    tmux new-window -t "$SESSION" -n "Terminal"
    #tmux split-window -v -p 40
    #tmux split-window -h 20
    tmux split-window -h -t "$SESSION:Terminal"
    tmux split-window -v -t "$SESSION:Terminal"
    tmux select-pane -t "$SESSION:Terminal.1"
    tmux split-window -v -t "$SESSION:Terminal"
    # Equalise them to exactly 25% each
    tmux select-layout -t "$SESSION:Terminal" tiled

    #tmux split-window -h -t "$SESSION:Terminal.1"
    #tmux split-window -h -t "$SESSION:Terminal.2"

    # Send startup commands to splits
    tmux send-keys -t "$SESSION:Terminal.0" "echo '0'" C-m
    tmux send-keys -t "$SESSION:Terminal.1" "echo '1'" C-m
    tmux send-keys -t "$SESSION:Terminal.2" "echo '2'" C-m
    tmux send-keys -t "$SESSION:Terminal.3" "htop" C-m

    # Refocus back on the editor
    tmux select-window -t "$SESSION:Editor"
else
    echo "Session '$SESSION' already exists. Attaching..."
fi

# Attach to the session
tmux attach-session -t "$SESSION"
