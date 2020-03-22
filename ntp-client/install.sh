#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Installing ntp-client
if package_install ntp; then
    # NTP default configuration is only a client one
    start_doing "Synchronizing the system clock"
    systemctl stop ntp.service
    if ntpd -g > /dev/null 2>&1; then
        log "ntp time synchronization successful"
        finished_doing "$OK" "System clock synchronized via NTP"
    else
        log "error: failed to synchronize the system clock"
        finished_doing "$WARN" "Failed to synchronize the system clock!"
        retval=1
    fi
    systemctl start ntp.service
else
    retval=1
fi

# Return value
exit $retval

