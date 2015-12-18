#!/bin/bash

# Dependancies
DEPENDENCIES="bash.bashrc"

# Load environment
. env.sh || exit 1

# Reconfiguring bash
echo -en "$UNKNOWN Updating bash configuration..."
if ! diff bash.bashrc /etc/bash.bashrc &> /dev/null; then
    cp bash.bashrc /etc/bash.bashrc
    log "bash configuration updated"
    echo -en "\r$OK Configuration updated: bash   \n"
else
    log "bash configuration up-to-date, nothing to do"
    echo -en "\r$OK Nothing to do for: bash       \n"
fi

# Return value
exit $retval

