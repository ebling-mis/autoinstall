#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Updating Flash plugin if installed
if [ -x /usr/sbin/update-flashplugin-nonfree ]; then
    start_doing "Updating flashplugin-nonfree"
    if update-flashplugin-nonfree --install > /dev/null 2>&1; then
        log "updated flash plugin"
        finished_doing "$OK" "Update completed: flashplugin-nonfree"
    else
        log "warning: failed to update flash plugin"
        finished_doing "$WARN" "Failed to update flash plugin!"
    fi
else
    log "flash plugin is not installed, skipping"
fi

# Return value
exit $retval

