#!/bin/sh

# Dependancies
DEPENDENCIES="bash.bashrc"

# Load environment
. ./env.sh || exit 1

# Reconfiguring bash
start_doing "Updating bash configuration"
if ! diff bash.bashrc /etc/bash.bashrc > /dev/null 2>&1; then
    cp bash.bashrc /etc/bash.bashrc
    log "bash configuration updated"
    finished_doing "$OK" "Configuration updated: bash"
else
    log "bash configuration up-to-date, nothing to do"
    finished_doing "$OK" "Nothing to do for: bash"
fi

# Return value
exit $retval

