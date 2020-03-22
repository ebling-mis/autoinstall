#!/bin/sh

# Dependancies
DEPENDENCIES="limits.conf"

# Load environment
. ./env.sh || exit 1

# Reconfigure resource limits to users
start_doing "Updating pam configuration"
if ! diff limits.conf /etc/security/limits.conf > /dev/null 2>&1; then
    cp limits.conf /etc/security/limits.conf
    log "pam configuration updated"
    finished_doing "$OK" "Configuration updated: pam"
else
    log "pam configuration up-to-date, nothing to do"
    finished_doing "$OK" "Nothing to do for: pam"
fi

# Return value
exit $retval

