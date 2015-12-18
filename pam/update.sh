#!/bin/bash

# Dependancies
DEPENDENCIES="limits.conf"

# Load environment
. env.sh || exit 1

# Reconfigure resource limits to users
echo -en "$UNKNOWN Updating pam configuration..."
if ! diff limits.conf /etc/security/limits.conf &> /dev/null; then
    cp limits.conf /etc/security/limits.conf
    log "pam configuration updated"
    echo -en "\r$OK Configuration updated: pam   \n"
else
    log "pam configuration up-to-date, nothing to do"
    echo -en "\r$OK Nothing to do for: pam       \n"
fi

# Return value
exit $retval

