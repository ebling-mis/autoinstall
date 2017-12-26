#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Updating Flash plugin if installed
if [ -x /usr/sbin/update-flashplugin-nonfree ]; then
    echo -en "$UNKNOWN Updating flashplugin-nonfree..."
    if update-flashplugin-nonfree --install &> /dev/null; then
        log "updated flash plugin"
        echo -en "\r$OK Update completed: flashplugin-nonfree\n"
    else
        log "warning: failed to update flash plugin"
        echo -en "\r$WARN Failed to update flash plugin!\n"
    fi
else
    log "flash plugin is not installed, skipping"
fi

# Return value
exit $retval

