#!/usr/bin/env bash

# cleanup_lock.sh
#
# 1. Checks for $GITEA_HOME/gitea/gitea/queues/common/LOCK
# 2. Prompts the user to confirm deletion
# 3. Deletes if the user answers y or Y
# 4. Exits without doing anything otherwise

# Resolve the target file path
LOCK_FILE="${GITEA_HOME}/gitea/gitea/queues/common/LOCK"

# If the lock file doesn't exist, nothing to do
if [[ ! -e "$LOCK_FILE" ]]; then
    echo "No lock file found at: $LOCK_FILE"
    exit 0
fi

# Prompt the user
read -rp "Lock file found at $LOCK_FILE. Delete it? (y/N): " confirm

# Normalise input to lowercase for comparison
case "${confirm,,}" in
    y)
        rm -f "$LOCK_FILE"
        echo "Lock file deleted."
        ;;
    *)
        echo "Deletion aborted."
        ;;
esac
