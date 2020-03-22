#!/bin/sh

# Dependancies
DEPENDENCIES="gitconfig"

# Load environment
. ./env.sh || exit 1

# Reconfiguring git
start_doing "Updating git configuration"
if ! diff gitconfig /etc/gitconfig > /dev/null 2>&1; then
    cp gitconfig /etc/gitconfig
    log "git configuration updated"
    finished_doing "$OK" "Configuration updated: git"
else
    log "git configuration up-to-date, nothing to do"
    finished_doing "$OK" "Nothing to do for: git"
fi

# Return value
exit $retval

